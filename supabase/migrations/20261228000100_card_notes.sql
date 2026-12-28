-- As anotações seguem as políticas de acesso do próprio card.
alter table public.cards
  add column if not exists notes text not null default '';
