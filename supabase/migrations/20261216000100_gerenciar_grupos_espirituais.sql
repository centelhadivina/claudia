-- Os vínculos passam a ser a fonte de dados da gestão e dos relatórios.
alter table public.grupo_membros
  add column funcao text not null default 'Participante',
  add column atividade_espiritual text;

create unique index grupos_espirituais_nome on public.grupos (lower(trim(nome)))
  where tipo = 'grupo_trabalho_espiritual' and ativo;

-- As políticas permissivas existentes são compartilhadas com outros módulos.
create policy espiritual_excluir on public.grupos as restrictive for delete
  using (tipo <> 'grupo_trabalho_espiritual' or
    (id <> 'gte_sem_grupo' and public.get_user_nivel_permissao() = 4));
create policy espiritual_inserir on public.grupos as restrictive for insert
  with check (tipo <> 'grupo_trabalho_espiritual' or
    (public.get_user_nivel_permissao() >= 2 and trim(nome) <> '' and ativo));
create policy espiritual_editar on public.grupos as restrictive for update
  using (tipo <> 'grupo_trabalho_espiritual' or
    (id <> 'gte_sem_grupo' and public.get_user_nivel_permissao() >= 2))
  with check (tipo <> 'grupo_trabalho_espiritual' or
    (public.get_user_nivel_permissao() >= 2 and trim(nome) <> ''));

-- Impede contornar a exclusão trocando o tipo ou desativando o grupo.
create function public.proteger_grupo_espiritual() returns trigger
language plpgsql set search_path = '' as $$
begin
  if old.tipo = 'grupo_trabalho_espiritual' and
    (old.tipo is distinct from new.tipo or old.id is distinct from new.id
      or old.ativo is distinct from new.ativo)
    and current_user in ('authenticated','anon')
    and public.get_user_nivel_permissao() is distinct from 4 then
    raise insufficient_privilege;
  end if;
  return new;
end
$$;
create trigger proteger_grupo_espiritual before update on public.grupos
  for each row execute function public.proteger_grupo_espiritual();

create policy espiritual_vinculos on public.grupo_membros as restrictive for all
  using (not exists (select 1 from public.grupos g where g.id = grupo_id
    and g.tipo = 'grupo_trabalho_espiritual') or public.get_user_nivel_permissao() >= 2)
  with check (not exists (select 1 from public.grupos g where g.id = grupo_id
    and g.tipo = 'grupo_trabalho_espiritual') or
    (public.get_user_nivel_permissao() >= 2 and grupo_id <> 'gte_sem_grupo'
      and funcao in ('Líder','Participante')
      and exists (select 1 from public.membros_historico m where m.id::text = membro_id
        and upper(trim(m.status)) = 'MEMBRO ATIVO')));
alter view public.membros_por_grupo set (security_invoker = true);

-- Importação única, apenas por correspondência exata. Preserva o histórico.
insert into public.grupo_membros (grupo_id,membro_id,membro_nome,nucleo)
select g.id,m.id::text,m.nome,coalesce(m.nucleo,'')
from public.membros_historico m join public.grupos g
  on lower(trim(m.grupo_trabalho_espiritual)) = lower(trim(g.nome))
where g.tipo = 'grupo_trabalho_espiritual' and g.ativo and g.id <> 'gte_sem_grupo'
  and upper(trim(m.status)) = 'MEMBRO ATIVO'
on conflict (grupo_id,membro_id) do nothing;
