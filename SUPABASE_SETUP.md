# Integração com Supabase

## Configuração Inicial

O projeto já está configurado para usar o Supabase como backend. Siga os passos abaixo para completar a configuração:

### 1. Obter a Publishable Key do Supabase

1. Acesse o dashboard do seu projeto Supabase: https://lnzhgnwwzvpplhaxqbvq.supabase.co
2. Navegue até **Settings** > **API Keys**
3. Na seção **"Publishable key"**, copie a chave do item **"default"**
   - A chave é um token JWT longo que começa com `eyJ...`
   - Esta é a chave pública, segura para usar no frontend
4. Cole a chave no arquivo `lib/core/constants/supabase_constants.dart`

```dart
static const String supabaseAnonKey = 'eyJhbGci...sua_chave_completa_aqui';
```

> ⚠️ **IMPORTANTE**: Não confunda com a "Secret key"! A Secret key só deve ser usada em servidores backend, NUNCA no código do cliente.

### 2. Estrutura de Arquivos Criados

- `lib/core/constants/supabase_constants.dart` - Constantes de configuração
- `lib/core/services/supabase_service.dart` - Serviço principal do Supabase
- Atualização no `lib/core/di/injection_container.dart` - Injeção de dependência
- Atualização no `lib/main.dart` - Inicialização do Supabase

### 3. Como Usar o Supabase Service

#### Obtendo o Cliente Supabase

```dart
import 'package:centelha_claudia/core/services/supabase_service.dart';

// Obter instância do serviço
final supabaseService = SupabaseService.instance;

// Acessar o cliente
final client = supabaseService.client;
```

#### Operações de Banco de Dados

**Consultar dados:**

```dart
final response = await supabaseService.client
    .from('membros')
    .select();
```

**Inserir dados:**

```dart
await supabaseService.client
    .from('membros')
    .insert({
      'nome': 'João Silva',
      'email': 'joao@example.com',
    });
```

**Atualizar dados:**

```dart
await supabaseService.client
    .from('membros')
    .update({'nome': 'João Pedro Silva'})
    .eq('id', 123);
```

**Deletar dados:**

```dart
await supabaseService.client
    .from('membros')
    .delete()
    .eq('id', 123);
```

#### Autenticação

**Fazer login:**

```dart
final response = await supabaseService.client.auth.signInWithPassword(
  email: 'user@example.com',
  password: 'password',
);
```

**Registrar novo usuário:**

```dart
final response = await supabaseService.client.auth.signUp(
  email: 'user@example.com',
  password: 'password',
);
```

**Fazer logout:**

```dart
await supabaseService.client.auth.signOut();
```

**Verificar usuário autenticado:**

```dart
final isAuthenticated = supabaseService.isAuthenticated;
final currentUser = supabaseService.currentUser;
```

**Monitorar mudanças de autenticação:**

```dart
supabaseService.authStateChanges.listen((AuthState state) {
  // Reagir a mudanças de autenticação
  final user = state.session?.user;
});
```

### 4. Criando Tabelas no Supabase

Acesse o SQL Editor no dashboard do Supabase e execute comandos para criar suas tabelas. Exemplo:

```sql
-- Tabela de membros
CREATE TABLE membros (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE,
  telefone VARCHAR(20),
  data_nascimento DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar Row Level Security (RLS)
ALTER TABLE membros ENABLE ROW LEVEL SECURITY;

-- Criar políticas de acesso
CREATE POLICY "Membros são visíveis para usuários autenticados"
  ON membros FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Membros podem ser inseridos por usuários autenticados"
  ON membros FOR INSERT
  TO authenticated
  WITH CHECK (true);
```

### 5. Integrando nos Datasources

Exemplo de como adaptar um datasource para usar o Supabase:

```dart
import '../../../core/services/supabase_service.dart';

class MembroDatasourceSupabase implements MembroDatasource {
  final SupabaseService _supabaseService;

  MembroDatasourceSupabase(this._supabaseService);

  @override
  Future<List<Membro>> listarMembros() async {
    final response = await _supabaseService.client
        .from('membros')
        .select();

    return (response as List)
        .map((json) => Membro.fromJson(json))
        .toList();
  }

  @override
  Future<void> criarMembro(Membro membro) async {
    await _supabaseService.client
        .from('membros')
        .insert(membro.toJson());
  }

  @override
  Future<void> atualizarMembro(Membro membro) async {
    await _supabaseService.client
        .from('membros')
        .update(membro.toJson())
        .eq('id', membro.id);
  }

  @override
  Future<void> deletarMembro(String id) async {
    await _supabaseService.client
        .from('membros')
        .delete()
        .eq('id', id);
  }
}
```

### 6. Tratamento de Erros

```dart
try {
  final response = await supabaseService.client
      .from('membros')
      .select();
  // Processar resposta
} on PostgrestException catch (error) {
  // Erro do banco de dados
  print('Erro do banco: ${error.message}');
} on AuthException catch (error) {
  // Erro de autenticação
  print('Erro de autenticação: ${error.message}');
} catch (error) {
  // Outro erro
  print('Erro: $error');
}
```

## 🚨 Corrigindo Erro "Failed to fetch"

Se você está recebendo erros como:

```
❌ ClientException: Failed to fetch, uri=https://lnzhgnwwzvpplhaxqbvq.supabase.co/rest/v1/membros_historico
❌ ClientException: Failed to fetch, uri=https://lnzhgnwwzvpplhaxqbvq.supabase.co/rest/v1/consultas
❌ ClientException: Failed to fetch, uri=https://lnzhgnwwzvpplhaxqbvq.supabase.co/rest/v1/cadastro
❌ ClientException: Failed to fetch, uri=https://lnzhgnwwzvpplhaxqbvq.supabase.co/rest/v1/usuarios_sistema
```

**Causa**: As tabelas estão protegidas por RLS (Row Level Security) mas não têm políticas públicas configuradas.

### Solução Passo a Passo:

#### 1️⃣ Acesse o Supabase Dashboard

Abra no navegador: **https://lnzhgnwwzvpplhaxqbvq.supabase.co**

#### 2️⃣ Abra o SQL Editor

No menu lateral esquerdo, clique no ícone **`</>`** (SQL Editor)

![Menu lateral com SQL Editor destacado]

Ou navegue: **SQL Editor** > **New query**

#### 3️⃣ Cole o Script de Correção

Abra o arquivo do projeto: **`scripts/fix_rls_all_tables.sql`**

Copie TODO o conteúdo e cole no SQL Editor do Supabase.

#### 4️⃣ Execute o Script

- Clique no botão **RUN** (canto inferior direito) ou pressione **Ctrl+Enter** (Windows/Linux) ou **Cmd+Enter** (Mac)
- Aguarde a mensagem de sucesso ✅

#### 5️⃣ Verifique as Políticas

No final do script, você verá uma tabela mostrando todas as políticas criadas:

```
schemaname | tablename           | policyname                     | ...
public     | membros_historico   | membros_historico_read_public  | ...
public     | consultas           | consultas_read_public          | ...
public     | cadastro            | cadastro_read_public           | ...
public     | usuarios_sistema    | usuarios_sistema_read_public   | ...
```

#### 6️⃣ Reinicie a Aplicação Flutter

No terminal, pare a aplicação (Ctrl+C) e execute novamente:

```bash
flutter run -d chrome
```

### ✅ O que o Script Faz

O script configura políticas RLS que permitem:

| Operação                 | Permissão                |
| ------------------------ | ------------------------ |
| **Leitura (SELECT)**     | ✅ Qualquer um (público) |
| **Inserção (INSERT)**    | 🔒 Apenas autenticados   |
| **Atualização (UPDATE)** | 🔒 Apenas autenticados   |
| **Exclusão (DELETE)**    | 🔒 Apenas autenticados   |

**Tabelas afetadas:**

- `membros_historico`
- `consultas`
- `cadastro`
- `usuarios_sistema`

### 🔍 Verificando se Funcionou

Após reiniciar, você deve ver no console:

```
✅ [MEMBROS] X membros carregados do Supabase
✅ [CADASTRO] X usuários carregados
```

Ao invés de erros `Failed to fetch`.

---

## Próximos Passos

1. ✅ ~~Obter e configurar a `supabaseAnonKey`~~ (CONCLUÍDO)
2. ✅ ~~Criar as tabelas necessárias no Supabase~~ (CONCLUÍDO)
3. ✅ ~~Configurar Row Level Security (RLS) para segurança~~ (CONCLUÍDO)
4. ✅ ~~Adaptar os datasources existentes para usar o Supabase~~ (CONCLUÍDO)
5. ⏳ Implementar a autenticação real usando Supabase Auth
6. ⏳ Testar todas as operações de CRUD

## Recursos Úteis

- [Documentação do Supabase Flutter](https://supabase.com/docs/reference/dart/introduction)
- [Dashboard do Projeto](https://lnzhgnwwzvpplhaxqbvq.supabase.co)
- [Supabase Auth](https://supabase.com/docs/guides/auth)
- [Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)

## Banco compartilhado

As quatro migrações de grupos, advertências e financeiro de 16 e 17/12/2026 já foram aplicadas no Supabase compartilhado com o Centelha. Não as reaplique nesse banco. Os scripts SQL em `test/` usam transações com rollback.

## Criação de usuários do sistema

A criação de usuário exige uma sessão válida de administrador ativo (nível 4).
O app chama a Edge Function `create-system-user`, que cria a conta no Supabase
Auth e o perfil em `public.usuarios_sistema`. A senha é enviada somente à
função e não é gravada na tabela.

Para habilitar o fluxo em um ambiente:

1. Aplique a migração `supabase/migrations/20261217000300_usuarios_sistema_fields.sql`.
2. Publique a função `supabase/functions/create-system-user` com o Supabase CLI:

   ```bash
   supabase functions deploy create-system-user
   ```

As chaves de API necessárias são fornecidas automaticamente ao ambiente da
Edge Function pelo Supabase. Não é preciso cadastrá-las manualmente; nunca
copie uma chave secreta para o app ou para o repositório.

O cadastro só é considerado concluído quando Auth e o perfil forem criados. Se
a gravação do perfil falhar, a função tenta remover a conta Auth recém-criada.

## Recuperação de senha por código

Em Authentication → Email Templates → Reset Password, inclua o código no corpo do e-mail. O diálogo do app usa o e-mail cadastrado, mesmo quando o login é feito por número de cadastro. Confira se outros aplicativos usam o mesmo modelo antes de remover o link padrão.

```html
<p>Digite este código no Centelha para redefinir sua senha.</p>
<p><strong>{{ .Token }}</strong></p>
<p>Se você não solicitou a alteração, ignore esta mensagem.</p>
```

O app verifica o código com `OtpType.recovery` em uma sessão temporária em memória. Após alterar a senha, solicita o encerramento global das sessões e retorna ao login. Se fechar o diálogo depois de verificar o código, solicite um novo.

Para validar em homologação, use uma conta de teste ativa com caixa de entrada acessível. Confira o envio, teste um código incorreto, use o código correto e salve uma senha diferente. Verifique que o app continua na tela de login, que a senha antiga falha e que a nova funciona pelo fluxo normal de login. Respeite os limites de envio e a validade do código configurados no projeto.

[Modelos de e-mail do Supabase](https://supabase.com/docs/guides/auth/auth-email-templates)

## Advertências e suspensões

A migração `20261217000100_advertencias_suspensoes.sql` requer a tabela
`membros_historico` e a função `get_user_nivel_permissao()`. O menu está
disponível para usuários ativos de nível 2 ou superior. A tabela guarda uma
cópia do nome e do cadastro na inclusão. O banco registra as versões em
`advertencias_historico` e limita a edição a pontos e status por 720 horas.

A visão `advertencias_resumo` soma por cadastro e ano civil de São Paulo.
CANCELADO não pontua. A partir de 7 pontos a situação anual é AMARELO.
A partir de 10 pontos, com suspensão manual não cancelada ou com status
SUSPENSO, a situação anual é SUSPENSO. Isso não altera o acesso ao aplicativo.
O teste `test/advertencias_sql.sql` roda em transação com rollback e precisa
de um perfil ativo de nível 2 e um membro disponível.

### Integração futura de SMS e push

Por padrão, o aplicativo não envia mensagens. Quando houver um provedor,
implemente e publique uma Edge Function autenticada no projeto Supabase.
Configure o nome no build Flutter com
`--dart-define=ADVERTENCIAS_NOTIFICAR_FUNCTION=notificar-advertencia`.
O valor é o nome da função. Guarde os segredos do provedor somente no servidor.

O app chama a função com os campos `advertencia_id`, `versao` e `canal`
(`sms` ou `push`). A função deve validar a sessão e a permissão, confirmar
a versão e rejeitar ocorrências canceladas, resolver o telefone ou token
do dispositivo pelo cadastro e evitar envios duplicados. Use mensagem
genérica sem expor motivo ou pontos na tela bloqueada. Responda HTTP 200
com `{"enviado":true}` somente após confirmação do provedor. O aplicativo
mantém o status da ocorrência sob controle do operador.
