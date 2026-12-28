-- Execute uma vez no SQL Editor. Nenhuma alteração em cards ou em Storage.
begin;
create schema if not exists private;
create table private.identification_attempts (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  started timestamptz not null,
  busy_until timestamptz not null,
  blocked_until timestamptz
);
create index identification_owner on private.identification_attempts(owner_id,started);
create index identification_time on private.identification_attempts(started);
alter table private.identification_attempts enable row level security;
revoke all on private.identification_attempts from public, anon, authenticated;

-- A função autenticada chama estas RPCs com a credencial interna do servidor.
-- O cliente nunca fornece o usuário, os limites ou o relógio.
create function public.identification_budget(
 p_owner uuid, p_limit integer, p_daily integer, p_minute integer,
 p_reserve boolean
) returns jsonb language plpgsql security definer set search_path = '' as $budget$
declare
 t timestamptz;
 day_start timestamp;
 renewal timestamptz;
 wait_until timestamptz;
 total integer;
 used integer;
 recent integer;
 attempt uuid;
begin
 if p_owner is null or least(p_limit,p_daily,p_minute)<1 or
   p_limit is null or p_daily is null or p_minute is null then
   raise exception 'Invalid configuration';
 end if;
 -- A contagem global e a reserva são indivisíveis, inclusive entre instâncias.
 perform pg_catalog.pg_advisory_xact_lock(78201433);
 t := clock_timestamp();
 day_start := date_trunc('day',t at time zone 'America/Sao_Paulo');
 renewal := (day_start + interval '1 day') at time zone 'America/Sao_Paulo';
 select count(*) filter(where started >= (date_trunc('day',t at time zone 'America/Los_Angeles') at time zone 'America/Los_Angeles')),
   count(*) filter(where owner_id=p_owner and started >= (day_start at time zone 'America/Sao_Paulo')),
   count(*) filter(where started > t-interval '1 minute'),
   greatest(max(blocked_until),max(busy_until) filter(where owner_id=p_owner))
 into total, used, recent, wait_until from private.identification_attempts;
 if recent >= p_minute then
   select greatest(wait_until, started + interval '1 minute') into wait_until
   from private.identification_attempts order by started desc offset (p_minute-1) limit 1;
 end if;
 if total>=p_daily then
   wait_until := greatest(wait_until,(date_trunc('day',t at time zone 'America/Los_Angeles')+interval '1 day') at time zone 'America/Los_Angeles');
 end if;
 if used>=p_limit then
   wait_until := greatest(renewal,wait_until);
 end if;
 if wait_until<=t then wait_until:=null; end if;
 if p_reserve and wait_until is null then
   delete from private.identification_attempts where started<t-interval '2 days'
     and (blocked_until is null or blocked_until<t);
   attempt := gen_random_uuid();
   insert into private.identification_attempts(id,owner_id,started,busy_until)
   values(attempt,p_owner,t,t+interval '60 seconds');
   used:=used+1;
 end if;
 return jsonb_build_object('limit',p_limit,'used',used,'resetAt',renewal,
    'retryAt',wait_until,'attempt',attempt);
end;
$budget$;

create function public.identification_finish(p_attempt uuid, p_retry_seconds integer)
returns void language plpgsql security definer set search_path = '' as $finish$
begin
 perform pg_catalog.pg_advisory_xact_lock(78201433);
 update private.identification_attempts set busy_until=clock_timestamp(),
  blocked_until=case when p_retry_seconds>0 then
      clock_timestamp()+make_interval(secs=>least(p_retry_seconds,86400)) end
 where id=p_attempt;
end;
$finish$;
revoke all on function public.identification_budget(uuid,integer,integer,integer,boolean),
 public.identification_finish(uuid,integer) from public,anon,authenticated;
grant execute on function public.identification_budget(uuid,integer,integer,integer,boolean),
 public.identification_finish(uuid,integer) to service_role;
commit;
