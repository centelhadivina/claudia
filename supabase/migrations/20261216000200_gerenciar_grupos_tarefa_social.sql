-- Mesma proteção dos grupos espirituais, sem alterar os demais tipos.
create unique index grupos_tarefa_social_nome on public.grupos (tipo,lower(trim(nome)))
  where tipo in ('grupo_tarefa','acao_social') and ativo;

create policy tarefa_social_excluir on public.grupos as restrictive for delete
  using (tipo not in ('grupo_tarefa','acao_social') or
    (id <> 'gas_sem_grupo' and public.get_user_nivel_permissao() = 4));
create policy tarefa_social_inserir on public.grupos as restrictive for insert
  with check (tipo not in ('grupo_tarefa','acao_social') or
    (public.get_user_nivel_permissao() >= 2 and trim(nome) <> '' and ativo));
create policy tarefa_social_editar on public.grupos as restrictive for update
  using (tipo not in ('grupo_tarefa','acao_social') or
    (id <> 'gas_sem_grupo' and public.get_user_nivel_permissao() >= 2))
  with check (tipo not in ('grupo_tarefa','acao_social') or
    (public.get_user_nivel_permissao() >= 2 and trim(nome) <> ''));

create function public.proteger_grupo_tarefa_social() returns trigger
language plpgsql set search_path = '' as $$
begin
  if old.tipo in ('grupo_tarefa','acao_social') and
    (old.tipo is distinct from new.tipo or old.id is distinct from new.id
      or old.ativo is distinct from new.ativo)
    and current_user in ('authenticated','anon')
    and public.get_user_nivel_permissao() is distinct from 4 then
    raise insufficient_privilege;
  end if;
  return new;
end
$$;
create trigger proteger_grupo_tarefa_social before update on public.grupos
  for each row execute function public.proteger_grupo_tarefa_social();

create policy tarefa_social_vinculos on public.grupo_membros as restrictive for all
  using (not exists (select 1 from public.grupos g where g.id = grupo_id
    and g.tipo in ('grupo_tarefa','acao_social')) or public.get_user_nivel_permissao() >= 2)
  with check (not exists (select 1 from public.grupos g where g.id = grupo_id
    and g.tipo in ('grupo_tarefa','acao_social')) or
    (public.get_user_nivel_permissao() >= 2 and grupo_id <> 'gas_sem_grupo'
      and atividade_espiritual is null
      and exists (select 1 from public.grupos g where g.id = grupo_id and g.ativo and
        ((g.tipo = 'grupo_tarefa' and funcao in ('Líder','Membro')) or
         (g.tipo = 'acao_social' and funcao in ('Líder','Participante'))))
      and exists (select 1 from public.membros_historico m where m.id::text = membro_id
        and upper(trim(m.status)) = 'MEMBRO ATIVO')));

-- Importação única por correspondência exata, sem sobrescrever vínculos.
insert into public.grupo_membros (grupo_id,membro_id,membro_nome,nucleo,funcao)
select g.id,m.id::text,m.nome,coalesce(m.nucleo,''),
  case g.tipo when 'grupo_tarefa' then 'Membro' else 'Participante' end
from public.membros_historico m
cross join lateral (values ('grupo_tarefa',m.grupo_tarefa),('acao_social',m.acao_social)) v(tipo,nome)
join public.grupos g on g.tipo = v.tipo and lower(trim(v.nome)) = lower(trim(g.nome))
where g.ativo and g.id <> 'gas_sem_grupo' and upper(trim(m.status)) = 'MEMBRO ATIVO'
on conflict (grupo_id,membro_id) do nothing;
