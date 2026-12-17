create table public.advertencias (
  id uuid primary key default gen_random_uuid(),
  membro_id uuid not null references public.membros_historico(id) on delete restrict,
  cadastro text not null check (btrim(cadastro) <> ''),
  nome text not null check (btrim(nome) <> ''),
  tipo text not null check (tipo in ('ADVERTENCIA','SUSPENSAO')),
  pontos integer not null check (pontos >= 0),
  motivo text not null check (length(btrim(motivo)) between 1 and 2000),
  responsavel text not null check (length(btrim(responsavel)) between 1 and 150),
  status text not null default 'NOTIFICAR' check
    (status in ('ASSINADO','NOTIFICADO','CANCELADO','REVISAO','NOTIFICAR','SUSPENSO')),
  criado_em timestamptz not null default now(),
  criado_por uuid not null default auth.uid(),
  versao integer not null default 1
);
create index advertencias_data on public.advertencias (criado_em desc,id);
create index advertencias_cadastro on public.advertencias (cadastro);

create table public.advertencias_historico (
  advertencia_id uuid not null references public.advertencias(id),
  versao integer not null,
  pontos integer not null,
  status text not null,
  alterado_em timestamptz not null default now(),
  alterado_por uuid not null,
  primary key (advertencia_id,versao)
);

alter table public.advertencias enable row level security;
alter table public.advertencias_historico enable row level security;
revoke all on public.advertencias,public.advertencias_historico from public,anon,authenticated;
grant select on public.advertencias,public.advertencias_historico to authenticated;
grant insert (membro_id,tipo,pontos,motivo,responsavel,status) on public.advertencias to authenticated;
grant update (pontos,status) on public.advertencias to authenticated;

create policy advertencias_ler on public.advertencias for select to authenticated
  using (public.get_user_nivel_permissao() >= 2);
create policy advertencias_inserir on public.advertencias for insert to authenticated
  with check (public.get_user_nivel_permissao() >= 2 and criado_por = auth.uid());
create policy advertencias_editar on public.advertencias for update to authenticated
  using (public.get_user_nivel_permissao() >= 2 and now() < criado_em + interval '720 hours')
  with check (public.get_user_nivel_permissao() >= 2 and now() < criado_em + interval '720 hours');
create policy advertencias_historico_ler on public.advertencias_historico for select to authenticated
  using (public.get_user_nivel_permissao() >= 2);

create function public.preparar_advertencia() returns trigger language plpgsql
set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    select btrim(m.cadastro),btrim(m.nome) into strict new.cadastro,new.nome
      from public.membros_historico m where m.id = new.membro_id;
  else
    if clock_timestamp() >= old.criado_em + interval '720 hours' then
      raise exception 'Prazo de edição encerrado';
    end if;
    if (new.id,new.membro_id,new.cadastro,new.nome,new.tipo,new.motivo,new.responsavel,new.criado_em,new.criado_por)
      is distinct from
       (old.id,old.membro_id,old.cadastro,old.nome,old.tipo,old.motivo,old.responsavel,old.criado_em,old.criado_por) then
      raise exception 'Somente pontos e status podem ser editados';
    end if;
    new.versao := old.versao + 1;
  end if;
  return new;
end $$;
create trigger preparar_advertencia before insert or update on public.advertencias
  for each row execute function public.preparar_advertencia();

create function public.auditar_advertencia() returns trigger language plpgsql
security definer set search_path = '' as $$
begin
  insert into public.advertencias_historico(advertencia_id,versao,pontos,status,alterado_por)
    values(new.id,new.versao,new.pontos,new.status,auth.uid());
  return new;
end $$;
revoke execute on function public.auditar_advertencia() from public,anon,authenticated;
create trigger auditar_advertencia after insert or update on public.advertencias
  for each row execute function public.auditar_advertencia();

-- A situação anual é independente do status de notificação da ocorrência.
create view public.advertencias_resumo with (security_invoker = true) as
with registros as (
  select a.*, (criado_em at time zone 'America/Sao_Paulo')::date as data_local,
         now() < criado_em + interval '720 hours' as editavel
  from public.advertencias a
), totais as (
  select r.*, sum(case when status='CANCELADO' then 0 else pontos end) over ano as pontos_ano,
    bool_or(status='SUSPENSO' or (tipo='SUSPENSAO' and status <> 'CANCELADO')) over ano as suspensao
  from registros r window ano as (partition by cadastro,extract(year from data_local))
)
select t.*, case when pontos_ano >= 10 or suspensao then 'SUSPENSO'
  when pontos_ano >= 7 then 'AMARELO' else 'NORMAL' end as situacao
from totais t;
revoke all on public.advertencias_resumo from public,anon,authenticated;
grant select on public.advertencias_resumo to authenticated;
