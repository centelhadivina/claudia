import { createClient } from "jsr:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: Record<string, unknown>, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function getDefaultApiKey(variableName: string): string | null {
  const rawKeys = Deno.env.get(variableName);
  if (!rawKeys) return null;

  try {
    const keys: unknown = JSON.parse(rawKeys);
    if (keys !== null && typeof keys === "object" && !Array.isArray(keys)) {
      const defaultKey = (keys as Record<string, unknown>).default;
      if (typeof defaultKey === "string") return defaultKey;
    }
  } catch (error) {
    console.error(`Unable to parse ${variableName}.`, error);
  }

  return null;
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ error: "Método não permitido." }, 405);
  }

  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return jsonResponse({ error: "Autenticação necessária." }, 401);
  }

  let input: Record<string, unknown>;
  try {
    const body: unknown = await request.json();
    if (body === null || typeof body !== "object" || Array.isArray(body)) {
      return jsonResponse({ error: "Dados inválidos." }, 400);
    }
    input = body as Record<string, unknown>;
  } catch {
    return jsonResponse({ error: "Corpo JSON inválido." }, 400);
  }

  const email = typeof input.email === "string"
    ? input.email.trim().toLowerCase()
    : "";
  const password = typeof input.password === "string" ? input.password : "";
  const nome = typeof input.nome === "string" ? input.nome.trim() : "";
  const nivelPermissao = input.nivel_permissao;
  const ativo = input.ativo;
  const financeiro = input.financeiro;
  const optionalStringFields = ["numero_cadastro", "username", "observacoes"];
  if (
    optionalStringFields.some((field) =>
      input[field] !== undefined &&
      input[field] !== null &&
      typeof input[field] !== "string"
    )
  ) {
    return jsonResponse({ error: "Dados opcionais inválidos." }, 400);
  }
  const numeroCadastro = typeof input.numero_cadastro === "string"
    ? input.numero_cadastro.trim() || null
    : null;
  const username = typeof input.username === "string"
    ? input.username.trim() || null
    : null;
  const observacoes = typeof input.observacoes === "string"
    ? input.observacoes.trim() || null
    : null;

  if (
    !email.includes("@") ||
    !nome ||
    password.length < 6 ||
    typeof nivelPermissao !== "number" ||
    ![1, 2, 3, 4].includes(nivelPermissao) ||
    typeof ativo !== "boolean" ||
    typeof financeiro !== "boolean" ||
    (numeroCadastro !== null && numeroCadastro.length > 10) ||
    (username !== null && username.length > 50)
  ) {
    return jsonResponse({ error: "Dados obrigatórios inválidos." }, 400);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = getDefaultApiKey("SUPABASE_PUBLISHABLE_KEYS") ??
    Deno.env.get("SUPABASE_ANON_KEY");
  const serviceRoleKey = getDefaultApiKey("SUPABASE_SECRET_KEYS") ??
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    console.error("Supabase function environment is incomplete.");
    return jsonResponse({ error: "Serviço de criação de usuários indisponível." }, 500);
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const authClient = createClient(supabaseUrl, anonKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const token = authorization.slice("Bearer ".length);
  const { data: authData, error: authError } = await authClient.auth.getUser(token);
  if (authError || !authData.user?.email) {
    return jsonResponse({ error: "Sessão inválida ou expirada." }, 401);
  }

  const { data: callerProfile, error: profileError } = await adminClient
    .from("usuarios_sistema")
    .select("nivel_permissao, ativo")
    .eq("email", authData.user.email.toLowerCase())
    .maybeSingle();

  if (profileError) {
    console.error("Unable to verify the requesting user's permissions.", profileError);
    return jsonResponse({ error: "Não foi possível validar suas permissões." }, 500);
  }
  if (callerProfile?.ativo !== true || callerProfile.nivel_permissao !== 4) {
    return jsonResponse({ error: "Somente administradores ativos podem criar usuários." }, 403);
  }

  const { data: createdAuth, error: createAuthError } = await adminClient.auth.admin
    .createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { nome },
    });

  if (createAuthError || !createdAuth.user) {
    console.error("Supabase Auth user creation failed.", createAuthError);
    return jsonResponse({ error: "Não foi possível criar a conta. Verifique se o email já está em uso." }, 409);
  }

  const { error: insertProfileError } = await adminClient
    .from("usuarios_sistema")
    .insert({
      id: createdAuth.user.id,
      numero_cadastro: numeroCadastro,
      nome,
      username,
      email,
      nivel_permissao: nivelPermissao,
      financeiro: nivelPermissao === 4 ? false : financeiro,
      ativo,
      observacoes,
    });

  if (insertProfileError) {
    const { error: rollbackError } = await adminClient.auth.admin
      .deleteUser(createdAuth.user.id);
    if (rollbackError) {
      console.error("Profile insert and Auth rollback both failed.", {
        profileError: insertProfileError,
        rollbackError,
      });
      return jsonResponse({
        error: "O perfil não foi salvo e a limpeza da conta Auth falhou. Contate o administrador.",
      }, 500);
    }

    console.error("Profile insert failed; the newly created Auth account was removed.", insertProfileError);
    return jsonResponse({ error: "Não foi possível salvar o perfil do usuário." }, 400);
  }

  return jsonResponse({ id: createdAuth.user.id, email }, 201);
});
