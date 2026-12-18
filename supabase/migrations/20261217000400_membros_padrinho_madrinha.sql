alter table public.membros_historico
  add column if not exists padrinho_batismo text,
  add column if not exists madrinha_batismo text;

update public.membros_historico as membro
set
  padrinho_batismo = coalesce(
    nullif(btrim(membro.padrinho_batismo), ''),
    nullif(btrim(parsed.nomes[1]), '')
  ),
  madrinha_batismo = coalesce(
    nullif(btrim(membro.madrinha_batismo), ''),
    nullif(
      btrim(regexp_replace(parsed.nomes[2], '[[:space:]]*[.]$', '')),
      ''
    )
  )
from (
  select
    id,
    regexp_match(
      observacoes,
      '(?i)padrinho[[:space:]]*:[[:space:]]*([^;[:cntrl:]]+)[[:space:]]*;[[:space:]]*madrinha[[:space:]]*:[[:space:]]*([^;[:cntrl:]]+)'
    ) as nomes
  from public.membros_historico
  where observacoes is not null
) as parsed
where membro.id = parsed.id
  and parsed.nomes is not null;
