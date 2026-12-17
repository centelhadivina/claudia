-- Financeiro é uma permissão independente da hierarquia de níveis.
alter table public.usuarios_sistema add column financeiro boolean not null default false;

-- A política existente permite atualizar o próprio perfil (por exemplo, ultimo_acesso).
-- Só administradores podem mudar os campos que autorizam acesso.
create function public.proteger_perfil_financeiro() returns trigger
language plpgsql set search_path = pg_catalog, public as $$
begin
  if current_user in ('authenticated','anon') and
    (new.financeiro,new.nivel_permissao,new.ativo,new.email,new.id) is distinct from
    (old.financeiro,old.nivel_permissao,old.ativo,old.email,old.id) and
    public.get_user_nivel_permissao() is distinct from 4 then
    raise insufficient_privilege;
  end if;
  return new;
end $$;
create trigger proteger_perfil_financeiro before update on public.usuarios_sistema
  for each row execute function public.proteger_perfil_financeiro();

create function public.acesso_financeiro() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.usuarios_sistema u
    where u.email=auth.jwt()->>'email' and u.ativo and (u.financeiro or u.nivel_permissao=4));
$$;
revoke all on function public.acesso_financeiro() from public,anon;
grant execute on function public.acesso_financeiro() to authenticated;

create table public.financeiro_ingressos (
  membro_id uuid primary key references public.membros_historico(id) on delete cascade,
  inicio date not null,
  pago_ate date
);
create function public.registrar_ingresso_financeiro() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if upper(trim(new.status))='MEMBRO ATIVO' then
    insert into public.financeiro_ingressos(membro_id,inicio)
    values(new.id,(now() at time zone 'America/Sao_Paulo')::date)
    on conflict (membro_id) do nothing;
  end if;
  return new;
end $$;
revoke execute on function public.registrar_ingresso_financeiro() from public,anon,authenticated;
create trigger registrar_ingresso_financeiro after insert or update of status on public.membros_historico
  for each row execute function public.registrar_ingresso_financeiro();
insert into public.financeiro_ingressos(membro_id,inicio,pago_ate)
select id,(coalesce(created_at,now()) at time zone 'America/Sao_Paulo')::date,date '2027-01-31'
from public.membros_historico where upper(trim(status))='MEMBRO ATIVO';

create table public.financeiro_config (
  ano int primary key check (ano between 1900 and 9999),
  mensalidade numeric(12,2) not null check(mensalidade>0 and mensalidade < 'Infinity'::numeric),
  dia_vencimento int not null default 11 check(dia_vencimento between 1 and 31)
);
insert into public.financeiro_config(ano,mensalidade,dia_vencimento) values (2026,80,11),(2027,80,11);
-- Posições nulas seguem o calendário. Uma alteração manual tem precedência.
create table public.financeiro_anual (
  membro_id uuid not null references public.financeiro_ingressos(membro_id) on delete restrict,
  ano int not null check(ano between 1900 and 9999),
  negociando boolean not null default false,
  anteriores numeric(12,2) not null default 0 check(anteriores>=0 and anteriores < 'Infinity'::numeric),
  meses text[] not null check(array_ndims(meses)=1 and cardinality(meses)=12 and
    array_remove(meses,null) <@ array['PAGO','EM ABERTO','A VENCER','ACORDO']),
  versao int not null default 1,
  alterado_por uuid not null default auth.uid(),
  alterado_em timestamptz not null default now(),
  primary key(membro_id,ano)
);
create table public.financeiro_acordos (
  id uuid primary key default gen_random_uuid(),
  membro_id uuid not null,
  ano int not null,
  meses int[] not null,
  total numeric(14,2) not null check(total>0),
  parcelas int not null check(parcelas>0),
  criado_em timestamptz not null default now(),
  criado_por uuid not null default auth.uid(),
  foreign key(membro_id,ano) references public.financeiro_anual(membro_id,ano)
);
create index financeiro_acordos_membro on public.financeiro_acordos(membro_id,ano);
alter table public.financeiro_acordos enable row level security;
revoke all on public.financeiro_acordos from public,anon,authenticated;
alter table public.financeiro_ingressos enable row level security;
alter table public.financeiro_anual enable row level security;
alter table public.financeiro_config enable row level security;
revoke all on public.financeiro_ingressos,public.financeiro_anual,public.financeiro_config from public,anon,authenticated;
grant select,insert,update on public.financeiro_config to authenticated;
create policy financeiro_config_acesso on public.financeiro_config for all to authenticated
 using (public.acesso_financeiro()) with check (public.acesso_financeiro());

create function public.financeiro_listar(p_ano int) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare resultado jsonb;
begin
 if not public.acesso_financeiro() then raise insufficient_privilege; end if;
 select jsonb_build_object(
   'hoje',(now() at time zone 'America/Sao_Paulo')::date,
   'config',(select to_jsonb(c) from public.financeiro_config c where c.ano=p_ano),
   'membros',coalesce(jsonb_agg(jsonb_build_object(
     'id',m.id,'matricula',m.cadastro,'nome',m.nome,'inicio',i.inicio,'pago_ate',i.pago_ate,
     'acordos',(select jsonb_agg(jsonb_build_object('meses',ac.meses,'total',ac.total,
       'parcelas',ac.parcelas,'data',(ac.criado_em at time zone 'America/Sao_Paulo')::date)
       order by ac.criado_em desc) from public.financeiro_acordos ac where ac.membro_id=m.id and ac.ano=p_ano),
     'negociando',a.negociando,'anteriores',a.anteriores,'meses',a.meses,'versao',a.versao
   ) order by m.nome,m.id),'[]'::jsonb))
 into resultado
 from public.financeiro_ingressos i join public.membros_historico m on m.id=i.membro_id
 left join public.financeiro_anual a on a.membro_id=m.id and a.ano=p_ano
 where upper(trim(m.status))='MEMBRO ATIVO' and extract(year from i.inicio)<=p_ano;
 return resultado;
end $$;

create function public.financeiro_salvar(p_membro uuid,p_ano int,p_anteriores numeric,p_meses text[],p_versao int,p_negociando boolean default false)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
 if not public.acesso_financeiro() then raise insufficient_privilege; end if;
 if not exists (select from public.financeiro_ingressos i join public.membros_historico m on m.id=i.membro_id
   where i.membro_id=p_membro and upper(trim(m.status))='MEMBRO ATIVO' and extract(year from i.inicio)<=p_ano)
 then return false; end if;
 if p_versao=0 then
   insert into public.financeiro_anual(membro_id,ano,anteriores,meses,negociando)
   values(p_membro,p_ano,p_anteriores,p_meses,p_negociando) on conflict do nothing;
 else
   update public.financeiro_anual set negociando=p_negociando,anteriores=p_anteriores,meses=p_meses,
     versao=versao+1,alterado_por=auth.uid(),alterado_em=now()
   where membro_id=p_membro and ano=p_ano and versao=p_versao;
 end if;
 return found;
end $$;

-- Nunca escolher arbitrariamente entre telefones divergentes.
create function public.financeiro_celular(p_membro uuid) returns text
language plpgsql stable security definer set search_path = '' as $$
declare telefone text;
begin
 if not public.acesso_financeiro() then raise insufficient_privilege; end if;
 select case when count(distinct numero)=1 then min(numero) end into telefone from (
   select nullif(regexp_replace(c."CELULAR",'[^0-9]','','g'),'') numero
   from public.membros_historico m join public.cadastro c on c."CADASTRO"=m.cadastro
   and lower(trim(c."NOME"))=lower(trim(m.nome))
   where m.id=p_membro and upper(trim(m.status))='MEMBRO ATIVO'
 ) contatos;
 return telefone;
end $$;
revoke all on function public.financeiro_listar(int),public.financeiro_salvar(uuid,int,numeric,text[],int,boolean),public.financeiro_celular(uuid) from public,anon;
grant execute on function public.financeiro_listar(int),public.financeiro_salvar(uuid,int,numeric,text[],int,boolean),public.financeiro_celular(uuid) to authenticated;


-- O acordo muda os meses e registra o parcelamento na mesma transação.
create function public.financeiro_acordar(p_membro uuid,p_ano int,p_meses int[],p_parcelas int,p_versao int,p_mensalidade numeric)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  cfg public.financeiro_config%rowtype;
  entrada public.financeiro_ingressos%rowtype;
  ficha public.financeiro_anual%rowtype;
  mes int; inicio_mes date; vencimento date;
begin
  if not public.acesso_financeiro() then raise insufficient_privilege; end if;
  select * into strict cfg from public.financeiro_config where ano=p_ano for share;
  if cfg.mensalidade is distinct from p_mensalidade or coalesce(cardinality(p_meses),0)=0
    or cardinality(p_meses)<>(select count(distinct x) from unnest(p_meses) x)
    or p_parcelas is null or p_parcelas not between 1 and least(120,cfg.mensalidade*100*cardinality(p_meses))
    then return false; end if;
  select * into strict entrada from public.financeiro_ingressos where membro_id=p_membro;
  select * into ficha from public.financeiro_anual where membro_id=p_membro and ano=p_ano for update;
  if coalesce(ficha.versao,0) is distinct from p_versao then return false; end if;
  ficha.meses:=coalesce(ficha.meses,array_fill(null::text,array[12]));
  foreach mes in array p_meses loop
    if mes not between 1 and 12 then return false; end if;
    inicio_mes:=make_date(p_ano,mes,1);
    vencimento:=least(inicio_mes+cfg.dia_vencimento-1,(inicio_mes+interval '1 month - 1 day')::date);
    if ficha.meses[mes] is null then
      if inicio_mes<date_trunc('month',entrada.inicio::timestamp)::date
        or inicio_mes<=entrada.pago_ate or (now() at time zone 'America/Sao_Paulo')::date<=vencimento
        then return false; end if;
    elsif ficha.meses[mes]<>'EM ABERTO' then return false;
    end if;
    ficha.meses[mes]:='ACORDO';
  end loop;
  if not public.financeiro_salvar(p_membro,p_ano,coalesce(ficha.anteriores,0),ficha.meses,p_versao)
    then return false; end if;
  insert into public.financeiro_acordos(membro_id,ano,meses,total,parcelas)
    values(p_membro,p_ano,p_meses,cfg.mensalidade*cardinality(p_meses),p_parcelas);
  return true;
end $$;
revoke all on function public.financeiro_acordar(uuid,int,int[],int,int,numeric) from public,anon;
grant execute on function public.financeiro_acordar(uuid,int,int[],int,int,numeric) to authenticated;
