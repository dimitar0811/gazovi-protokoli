-- Каса – Чепеларе. Изпълни целия SQL в Supabase SQL Editor.
create table if not exists public.cash_entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 month_key text not null,
 entry_date date not null,
 description text not null,
 income numeric(12,2) not null default 0 check (income >= 0),
 expense numeric(12,2) not null default 0 check (expense >= 0),
 created_at timestamptz not null default now(),
 check (not (income > 0 and expense > 0))
);

-- Поправя проверката за формат YYYY-MM и за вече създадена таблица.
alter table public.cash_entries drop constraint if exists cash_entries_month_key_check;
alter table public.cash_entries add constraint cash_entries_month_key_check check (month_key ~ '^[0-9]{4}-[0-9]{2}$');

-- Позволява датата на операцията да е извън отчетния месец.
-- month_key продължава да определя в кой месечен отчет принадлежи записът.
do $$
declare
 c record;
begin
 for c in
  select conname
  from pg_constraint
  where conrelid = 'public.cash_entries'::regclass
    and contype = 'c'
    and pg_get_constraintdef(oid) like '%to_char(entry_date%'
 loop
  execute format('alter table public.cash_entries drop constraint %I', c.conname);
 end loop;
end $$;

alter table public.cash_entries enable row level security;
drop policy if exists "cash_owner_select" on public.cash_entries;
drop policy if exists "cash_owner_insert" on public.cash_entries;
drop policy if exists "cash_owner_update" on public.cash_entries;
drop policy if exists "cash_owner_delete" on public.cash_entries;
create policy "cash_owner_select" on public.cash_entries for select to authenticated using (auth.uid() = user_id);
create policy "cash_owner_insert" on public.cash_entries for insert to authenticated with check (auth.uid() = user_id);
create policy "cash_owner_update" on public.cash_entries for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "cash_owner_delete" on public.cash_entries for delete to authenticated using (auth.uid() = user_id);
