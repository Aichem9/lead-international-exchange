-- 서울특별시교육청 LEAD 교사단 국제 교류 현황 · Supabase 스키마
-- 공개 읽기, 쓰기는 교사단 공용 비밀번호를 확인하는 RPC 함수로만 가능
create schema if not exists lead_private;
revoke all on schema lead_private from anon, authenticated;
create table lead_private.config (id int primary key default 1 check (id = 1), passcode_hash text not null);
insert into lead_private.config(id, passcode_hash) values (1, extensions.crypt('초기비밀번호', extensions.gen_salt('bf')));

create table public.lead_exchanges (
  id uuid primary key default gen_random_uuid(),
  event_date date not null, end_date date,
  category text not null, category_detail text,
  school text not null, countries text[] not null default '{}',
  description text not null default '' check (char_length(description) <= 300),
  teachers text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  check (end_date is null or end_date >= event_date)
);
alter table public.lead_exchanges enable row level security;
create policy "public read lead_exchanges" on public.lead_exchanges for select to anon, authenticated using (true);
-- 함수: lead_check_pass, lead_save_exchange, lead_delete_exchange, lead_change_pass (security definer)
