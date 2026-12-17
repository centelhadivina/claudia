begin;
do $$
declare
 claims text; admin_claims text; pessoa uuid; ano_atual int; dados jsonb;
 meses text[]:=array_fill(null::text,array[12]); antes int;
begin
 ano_atual:=extract(year from now() at time zone 'America/Sao_Paulo');
 select json_build_object('role','authenticated','email',email,'sub',gen_random_uuid())::text into strict claims
   from public.usuarios_sistema where ativo and nivel_permissao=2 and not financeiro limit 1;
 select json_build_object('role','authenticated','email',email,'sub',gen_random_uuid())::text into strict admin_claims
   from public.usuarios_sistema where ativo and nivel_permissao=4 limit 1;
 perform set_config('request.jwt.claims',claims,true);
 set local role authenticated;
 begin
   perform public.financeiro_listar(ano_atual);
   raise exception 'Secretaria não deveria listar';
 exception when insufficient_privilege then null; end;
 begin
   update public.usuarios_sistema set financeiro=true where email=claims::jsonb->>'email';
   raise exception 'Escalada de perfil';
 exception when insufficient_privilege then null; end;
 perform set_config('request.jwt.claims',admin_claims,true);
 update public.usuarios_sistema set financeiro=true where email=claims::jsonb->>'email';
 if not found then raise exception 'Administrador sem permissão'; end if;
 dados:=public.financeiro_listar(ano_atual);
 antes:=jsonb_array_length(dados->'membros');
 reset role;
 select id into strict pessoa from public.membros_historico where status='ESTAGIÁRIO' limit 1;
 update public.membros_historico set status='MEMBRO ATIVO' where id=pessoa;
 perform set_config('request.jwt.claims',claims,true);
 set local role authenticated;
 dados:=public.financeiro_listar(ano_atual);
 if jsonb_array_length(dados->'membros')<>antes+1 then raise exception 'Inclusão automática'; end if;
 insert into public.financeiro_config(ano,mensalidade,dia_vencimento) values(ano_atual,100.15,10)
 on conflict (ano) do update set mensalidade=excluded.mensalidade;
 meses[1]:='EM ABERTO';
 if not public.financeiro_salvar(pessoa,ano_atual,2.55,meses,0) then raise exception 'Inclusão'; end if;
 if public.financeiro_salvar(pessoa,ano_atual,2.55,meses,0) then raise exception 'Versão duplicada'; end if;
 meses[1]:='PAGO';
 if not public.financeiro_salvar(pessoa,ano_atual,3.55,meses,1) then raise exception 'Edição'; end if;
 if not exists(select from jsonb_array_elements(public.financeiro_listar(ano_atual)->'membros') r
 where r->>'id'=pessoa::text and r->'meses'->>0='PAGO' and (r->>'anteriores')::numeric=3.55)
 then raise exception 'Saldo'; end if;
 if public.financeiro_acordar(pessoa,ano_atual,array[1],2,2,100.15) then raise exception 'Acordo com mês pago'; end if;
 meses[1]:='EM ABERTO';
 perform public.financeiro_salvar(pessoa,ano_atual,3.55,meses,2);
 if not public.financeiro_acordar(pessoa,ano_atual,array[1],3,3,100.15) then raise exception 'Acordo'; end if;
 if not exists(select from jsonb_array_elements(public.financeiro_listar(ano_atual)->'membros') r
 where r->>'id'=pessoa::text and r->'meses'->>0='ACORDO' and (r->'acordos'->0->>'total')::numeric=100.15
 and (r->'acordos'->0->>'parcelas')::int=3) then raise exception 'Parcelas'; end if;
 perform public.financeiro_celular(pessoa);
 reset role;
end $$;
rollback;
