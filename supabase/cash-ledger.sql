-- Каса – Чепеларе. Изпълни целия SQL в Supabase SQL Editor.
-- ВАЖНО: замени UUID-а по-долу с твоя Auth User ID от Authentication -> Users.
create table if not exists public.cash_entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 month_key text not null check (month_key ~ '^\\d{4}-\\d{2}$'),
 entry_date date not null,
 description text not null,
 income numeric(12,2) not null default 0 check (income >= 0),
 expense numeric(12,2) not null default 0 check (expense >= 0),
 created_at timestamptz not null default now(),
 check (not (income > 0 and expense > 0)),
 check (to_char(entry_date,'YYYY-MM') = month_key)
);
alter table public.cash_entries enable row level security;
drop policy if exists "cash_owner_select" on public.cash_entries;
drop policy if exists "cash_owner_insert" on public.cash_entries;
drop policy if exists "cash_owner_update" on public.cash_entries;
drop policy if exists "cash_owner_delete" on public.cash_entries;
-- Постави тук UUID-ът на твоя профил, за да остане достъпът само за теб.
create policy "cash_owner_select" on public.cash_entries for select to authenticated using (auth.uid() = 'PASTE_YOUR_USER_UUID_HERE'::uuid and user_id = auth.uid());
create policy "cash_owner_insert" on public.cash_entries for insert to authenticated with check (auth.uid() = 'PASTE_YOUR_USER_UUID_HERE'::uuid and user_id = auth.uid());
create policy "cash_owner_update" on public.cash_entries for update to authenticated using (auth.uid() = 'PASTE_YOUR_USER_UUID_HERE'::uuid and user_id = auth.uid()) with check (auth.uid() = 'PASTE_YOUR_USER_UUID_HERE'::uuid and user_id = auth.uid());
create policy "cash_owner_delete" on public.cash_entries for delete to authenticated using (auth.uid() = 'PASTE_YOUR_USER_UUID_HERE'::uuid and user_id = auth.uid());
