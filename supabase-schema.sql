-- Jalankan di Supabase SQL Editor.
create table if not exists public.transactions (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  type text not null check (type in ('income','expense')),
  title text not null,
  category text not null,
  amount numeric(14,2) not null check (amount > 0),
  date date not null,
  note text default '',
  created_at timestamptz not null default now()
);

alter table public.transactions enable row level security;
create policy "Users can read their own transactions" on public.transactions for select using (auth.uid() = user_id);
create policy "Users can insert their own transactions" on public.transactions for insert with check (auth.uid() = user_id);
create policy "Users can delete their own transactions" on public.transactions for delete using (auth.uid() = user_id);
create policy "Users can update their own transactions" on public.transactions for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create index if not exists transactions_user_date_idx on public.transactions(user_id, date desc);
