-- Executar em transação e reverter. Não cria ocorrências permanentes.
begin;
do $$
declare
  claims text; pessoa uuid; primeiro uuid; segundo uuid; anterior uuid; valor int;
begin
  select json_build_object('role','authenticated','email',email,'sub',gen_random_uuid())::text
    into strict claims from public.usuarios_sistema where ativo and nivel_permissao=2 limit 1;
  select id into strict pessoa from public.membros_historico where cadastro is not null
    and nome is not null and not exists (select 1 from public.advertencias where membro_id=membros_historico.id) limit 1;
  perform set_config('request.jwt.claims',claims,true);
  insert into public.advertencias(membro_id,tipo,pontos,motivo,responsavel,criado_em)
    values(pessoa,'ADVERTENCIA',10,'Teste','Teste',date_trunc('year',now())-interval '45 days') returning id into anterior;
  set local role authenticated;
  insert into public.advertencias(membro_id,tipo,pontos,motivo,responsavel)
    values(pessoa,'ADVERTENCIA',7,'Teste','Teste') returning id into primeiro;
  if not exists(select from public.advertencias_resumo where id=primeiro and pontos_ano=7 and situacao='AMARELO') then raise exception 'Amarelo/ano'; end if;
  insert into public.advertencias(membro_id,tipo,pontos,motivo,responsavel,status)
    values(pessoa,'ADVERTENCIA',3,'Teste','Teste','REVISAO') returning id into segundo;
  if not exists(select from public.advertencias_resumo where id=primeiro and pontos_ano=10 and situacao='SUSPENSO') then raise exception 'Suspensão'; end if;
  update public.advertencias set pontos=4,status='CANCELADO' where id=segundo;
  if not exists(select from public.advertencias_resumo where id=segundo and pontos_ano=7 and situacao='AMARELO') then raise exception 'Cancelamento'; end if;
  select count(*) into valor from public.advertencias_historico where advertencia_id=segundo;
  if valor<>2 then raise exception 'Auditoria'; end if;
  update public.advertencias set pontos=0 where id=anterior;
  if found then raise exception 'Prazo'; end if;
  begin
    update public.advertencias set motivo='Alterado' where id=primeiro;
    raise exception 'Motivo editável';
  exception when insufficient_privilege then null; end;
  update public.advertencias set pontos=6,status='ASSINADO' where id=primeiro;
  if not exists(select from public.advertencias_resumo where id=primeiro and pontos_ano=6 and situacao='NORMAL') then raise exception 'Normal'; end if;
  insert into public.advertencias(membro_id,tipo,pontos,motivo,responsavel,status)
    values(pessoa,'SUSPENSAO',0,'Teste','Teste','SUSPENSO') returning id into segundo;
  if not exists(select from public.advertencias_resumo where id=primeiro and pontos_ano=6 and situacao='SUSPENSO') then raise exception 'Suspensão manual'; end if;
  update public.advertencias set status='CANCELADO' where id=segundo;
  if not exists(select from public.advertencias_resumo where id=primeiro and situacao='NORMAL') then raise exception 'Cancelamento da suspensão'; end if;
  begin
    delete from public.advertencias where id=primeiro;
    raise exception 'Exclusão permitida';
  exception when insufficient_privilege then null; end;
  perform set_config('request.jwt.claims','{}',true);
  if exists(select from public.advertencias_resumo) then raise exception 'Acesso indevido'; end if;
  reset role;
end $$;
rollback;
