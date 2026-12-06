create table if not exists public.roulette_records (
  id uuid primary key default gen_random_uuid(),
  organizer_user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 100),
  maximum_number integer not null check (maximum_number between 2 and 200),
  results jsonb not null default '[]'::jsonb check (jsonb_typeof(results) = 'array'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists roulette_records_organizer_updated_idx
  on public.roulette_records (organizer_user_id, updated_at desc);

alter table public.roulette_records enable row level security;

drop policy if exists "Organizers read their roulette records" on public.roulette_records;
create policy "Organizers read their roulette records"
  on public.roulette_records for select to authenticated
  using (organizer_user_id = auth.uid());

drop policy if exists "Organizers create their roulette records" on public.roulette_records;
create policy "Organizers create their roulette records"
  on public.roulette_records for insert to authenticated
  with check (organizer_user_id = auth.uid());

drop policy if exists "Organizers update their roulette records" on public.roulette_records;
create policy "Organizers update their roulette records"
  on public.roulette_records for update to authenticated
  using (organizer_user_id = auth.uid())
  with check (organizer_user_id = auth.uid());

drop policy if exists "Organizers delete their roulette records" on public.roulette_records;
create policy "Organizers delete their roulette records"
  on public.roulette_records for delete to authenticated
  using (organizer_user_id = auth.uid());

grant select, insert, update, delete on public.roulette_records to authenticated;
grant select, insert, update, delete on public.roulette_records to service_role;
