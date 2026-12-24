CREATE TABLE IF NOT EXISTS public.escalas_eventos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tipo TEXT NOT NULL CHECK (tipo IN ('atendimento', 'festa')),
    titulo TEXT NOT NULL,
    data DATE NOT NULL,
    horario TEXT NOT NULL,
    nucleo TEXT,
    designacoes JSONB NOT NULL DEFAULT '[]'::jsonb,
    notificacao_enviada_em TIMESTAMPTZ,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_escalas_eventos_data
    ON public.escalas_eventos (data DESC);

ALTER TABLE public.escalas_eventos ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS escalas_eventos_select_auth
    ON public.escalas_eventos;
CREATE POLICY escalas_eventos_select_auth
    ON public.escalas_eventos FOR SELECT TO authenticated
    USING (
        public.get_user_nivel_permissao() >= 3
        AND EXISTS (
            SELECT 1
            FROM public.usuarios_sistema
            WHERE email = auth.jwt()->>'email'
              AND ativo = TRUE
        )
    );

DROP POLICY IF EXISTS escalas_eventos_insert_auth
    ON public.escalas_eventos;
CREATE POLICY escalas_eventos_insert_auth
    ON public.escalas_eventos FOR INSERT TO authenticated
    WITH CHECK (
        public.get_user_nivel_permissao() >= 3
        AND EXISTS (
            SELECT 1
            FROM public.usuarios_sistema
            WHERE email = auth.jwt()->>'email'
              AND ativo = TRUE
        )
    );

DROP POLICY IF EXISTS escalas_eventos_update_auth
    ON public.escalas_eventos;
CREATE POLICY escalas_eventos_update_auth
    ON public.escalas_eventos FOR UPDATE TO authenticated
    USING (
        public.get_user_nivel_permissao() >= 3
        AND EXISTS (
            SELECT 1
            FROM public.usuarios_sistema
            WHERE email = auth.jwt()->>'email'
              AND ativo = TRUE
        )
    )
    WITH CHECK (
        public.get_user_nivel_permissao() >= 3
        AND EXISTS (
            SELECT 1
            FROM public.usuarios_sistema
            WHERE email = auth.jwt()->>'email'
              AND ativo = TRUE
        )
    );

DROP POLICY IF EXISTS escalas_eventos_delete_auth
    ON public.escalas_eventos;
CREATE POLICY escalas_eventos_delete_auth
    ON public.escalas_eventos FOR DELETE TO authenticated
    USING (
        public.get_user_nivel_permissao() >= 3
        AND EXISTS (
            SELECT 1
            FROM public.usuarios_sistema
            WHERE email = auth.jwt()->>'email'
              AND ativo = TRUE
        )
    );
