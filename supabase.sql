-- Выполните целиком в Supabase: SQL Editor -> New query -> Run
-- Скрипт безопасно запускать повторно (старые данные не удаляются)
create table if not exists items (
  id text primary key,
  sid text not null,
  t bigint not null,
  st text not null default 'pending',
  data jsonb not null
);
alter table items add column if not exists st text not null default 'pending';
create index if not exists items_sid_idx on items (sid);
create index if not exists items_t_idx on items (t desc);

create table if not exists users (
  id text primary key,
  ban bigint not null default 0,
  sus bigint not null default 0,
  tag text
);

create table if not exists config (
  id int primary key,
  data jsonb not null default '{}'
);

create table if not exists logs (
  id bigserial primary key,
  t bigint not null,
  uid text,
  name text,
  un text,
  act text,
  info text
);
create index if not exists logs_t_idx on logs (t desc);

-- Прямой доступ из браузера закрыт: политик нет, работает только серверная функция
alter table items enable row level security;
alter table users enable row level security;
alter table config enable row level security;
alter table logs enable row level security;

-- Публичное хранилище скриншотов (читать может любой, писать только сервер)
insert into storage.buckets (id, name, public) values ('shots', 'shots', true)
on conflict (id) do nothing;


-- Явно выдаём серверной роли Netlify доступ к таблицам.
-- RLS остаётся включённым; service_role обходит RLS, но для таблиц также нужны GRANT.
grant usage on schema public to service_role;
grant all privileges on table public.items, public.users, public.config, public.logs to service_role;
grant usage, select on all sequences in schema public to service_role;
alter default privileges in schema public grant all on tables to service_role;
alter default privileges in schema public grant usage, select on sequences to service_role;

-- Серверу разрешена загрузка скриншотов в bucket shots.
grant usage on schema storage to service_role;
grant all privileges on table storage.objects to service_role;
grant all privileges on table storage.buckets to service_role;

notify pgrst, 'reload schema';
