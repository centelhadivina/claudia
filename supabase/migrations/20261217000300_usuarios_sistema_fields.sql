alter table public.usuarios_sistema
  add column if not exists username varchar(50),
  add column if not exists financeiro boolean not null default false,
  add column if not exists observacoes text;
