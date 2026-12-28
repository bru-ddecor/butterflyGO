-- Teste em PostgreSQL descartável com um usuário fictício em auth.users.
begin;
do $test$
declare
 u uuid := '00000000-0000-0000-0000-000000000001';
 q jsonb;
begin
 assert not has_function_privilege('authenticated','public.identification_budget(uuid,integer,integer,integer,boolean)','EXECUTE');
 assert not has_function_privilege('anon','public.identification_finish(uuid,integer)','EXECUTE');
 q:=public.identification_budget(u,1,10,2,false);
 assert (q->>'used')::int=0;
 assert (q->>'resetAt')::timestamptz at time zone 'America/Sao_Paulo' =
  date_trunc('day',now() at time zone 'America/Sao_Paulo')+interval '1 day';
 q:=public.identification_budget(u,1,10,2,true);
 assert (q->>'used')::int=1 and q->>'attempt' is not null;
 perform public.identification_finish((q->>'attempt')::uuid,0);
 assert public.identification_budget(u,1,10,2,true)->>'attempt' is null;
 assert public.identification_budget(u,5,1,2,true)->>'attempt' is null;
 assert public.identification_budget(u,5,10,1,true)->>'attempt' is null;
 update private.identification_attempts set started=(date_trunc('day',now() at time zone 'America/Sao_Paulo') at time zone 'America/Sao_Paulo')-interval '2 minutes';
 q:=public.identification_budget(u,1,10,2,false);
 assert (q->>'used')::int=0;
 q:=public.identification_budget(u,5,10,2,true);
 assert q->>'attempt' is not null;
 assert public.identification_budget(u,5,10,2,true)->>'attempt' is null;
 perform public.identification_finish((q->>'attempt')::uuid,60);
 assert public.identification_budget(u,5,10,2,true)->>'attempt' is null;
end;
$test$;
rollback;
