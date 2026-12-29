-- Apenas catálogos do PostgreSQL. Não lê fotos, contas ou tentativas.
with alvo as (
  select to_regclass('private.identification_attempts') as tab
), esperado(assinatura, parametros, retorno, versao) as (
  values
    ('public.identification_budget(uuid,integer,integer,integer,boolean)',
     array['p_owner','p_limit','p_daily','p_minute','p_reserve'], 'jsonb', '8312a91c2e28690f5dd84945bbb5a94f'),
    ('public.identification_finish(uuid,integer)',
     array['p_attempt','p_retry_seconds'], 'void', '3f7ebea251eea63118985fcf49e66073')
), verificacoes(item, ok) as (
  select 'Tabela privada', exists(select from pg_class where oid=tab and relkind='r') from alvo
  union all
  select 'Colunas e tipos', (
    select array_agg(attname::text || ':' || atttypid::regtype::text ||
      case when attnotnull then '!' else '' end order by attnum)
    from pg_attribute where attrelid=tab and attnum>0 and not attisdropped
  ) = array['id:uuid!', 'owner_id:uuid!', 'started:timestamp with time zone!',
            'busy_until:timestamp with time zone!', 'blocked_until:timestamp with time zone'] from alvo
  union all
  select 'Chaves primária e estrangeira',
    exists(select from pg_constraint where conrelid=tab and contype='p' and conkey=array[1]::smallint[])
    and exists(select from pg_constraint c join pg_attribute a on a.attrelid=c.confrelid
      and a.attname='id' and c.confkey=array[a.attnum]
      where c.conrelid=tab and c.contype='f' and c.conkey=array[2]::smallint[]
      and c.confrelid=to_regclass('auth.users') and c.confdeltype='c' and c.convalidated)
    from alvo
  union all
  select 'Índices de cota', (select count(*)=2 from pg_index where indrelid=tab
    and indisvalid and indpred is null and
    ((indexrelid=to_regclass('private.identification_owner') and indkey::text='2 3')
    or (indexrelid=to_regclass('private.identification_time') and indkey::text='3'))) from alvo
  union all
  select 'RLS e acesso à tabela', (select relrowsecurity from pg_class where oid=tab)
    and not exists(select from pg_policy where polrelid=tab)
    and not has_table_privilege('anon',tab,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
    and not has_table_privilege('authenticated',tab,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
    from alvo
  union all
  select assinatura, p.prosecdef and 'search_path=""'=any(p.proconfig)
    and p.proargnames=parametros and p.prorettype::regtype::text=retorno
    and md5(replace(p.prosrc,chr(13),''))=versao
    and has_function_privilege('service_role',p.oid,'EXECUTE')
    and not has_function_privilege('authenticated',p.oid,'EXECUTE')
    and not has_function_privilege('anon',p.oid,'EXECUTE')
    from esperado left join pg_proc p on p.oid=to_regprocedure(assinatura)
)
select item, case when ok then 'OK' else 'REVISAR' end as resultado
from verificacoes order by item;
