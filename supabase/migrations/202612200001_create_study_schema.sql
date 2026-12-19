create schema if not exists study;

create table if not exists study.notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  study_date date not null,
  major text not null check (major in ('전공', '교육학')),
  subject text not null,
  content_html text not null default '',
  updated_at timestamptz not null default now(),
  unique (user_id, study_date, major, subject)
);

create table if not exists study.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  answer text not null,
  study_date date not null,
  review_date date not null default current_date,
  major text not null check (major in ('전공', '교육학')),
  subject text not null,
  source text not null check (source in ('형광펜', '따옴표')),
  known boolean not null,
  created_at timestamptz not null default now()
);

alter table study.notes enable row level security;
alter table study.reviews enable row level security;

create policy "Users can manage their own study notes"
on study.notes for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can manage their own study reviews"
on study.reviews for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

grant usage on schema study to authenticated;
grant select, insert, update, delete on study.notes to authenticated;
grant select, insert, update, delete on study.reviews to authenticated;

alter default privileges for role postgres in schema study
grant select, insert, update, delete on tables to authenticated;
