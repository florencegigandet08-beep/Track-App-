-- TrackApp Supabase Schema
-- Füge dieses SQL in Supabase > SQL Editor ein und klicke "Run"

-- 1. Profiles (wird automatisch bei Registrierung erstellt)
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  name text not null,
  role text not null check (role in ('coach', 'athlete')),
  category text, -- nur für Athleten: U12, U14, U16, U18, U20, U23, Aktive, Masters
  created_at timestamp with time zone default now()
);

-- Row Level Security aktivieren
alter table public.profiles enable row level security;

create policy "Jeder kann Profile lesen" on public.profiles for select using (true);
create policy "Nur eigenes Profil bearbeiten" on public.profiles for update using (auth.uid() = id);
create policy "Profil erstellen bei Registrierung" on public.profiles for insert with check (auth.uid() = id);

-- 2. Trainings
create table if not exists public.trainings (
  id uuid default gen_random_uuid() primary key,
  athlete_id uuid references public.profiles(id) on delete cascade not null,
  date date not null,
  type text not null, -- z.B. Kraft, Ausdauer, Technik, Wettkampf
  duration_minutes integer not null,
  intensity text check (intensity in ('Leicht', 'Mittel', 'Hart')),
  notes text,
  created_at timestamp with time zone default now()
);

alter table public.trainings enable row level security;

create policy "Athleten sehen eigene Trainings" on public.trainings for select using (auth.uid() = athlete_id);
create policy "Coaches sehen alle Trainings" on public.trainings for select using (
  exists (select 1 from public.profiles where id = auth.uid() and role = 'coach')
);
create policy "Athleten erstellen eigene Trainings" on public.trainings for insert with check (auth.uid() = athlete_id);
create policy "Athleten bearbeiten eigene Trainings" on public.trainings for update using (auth.uid() = athlete_id);
create policy "Athleten löschen eigene Trainings" on public.trainings for delete using (auth.uid() = athlete_id);

-- 3. Wettkämpfe
create table if not exists public.competitions (
  id uuid default gen_random_uuid() primary key,
  created_by uuid references public.profiles(id) not null,
  name text not null,
  date date not null,
  location text not null,
  categories text[], -- Welche Kategorien dürfen teilnehmen
  description text,
  registration_deadline date,
  created_at timestamp with time zone default now()
);

alter table public.competitions enable row level security;

create policy "Alle sehen Wettkämpfe" on public.competitions for select using (true);
create policy "Coaches erstellen Wettkämpfe" on public.competitions for insert with check (
  exists (select 1 from public.profiles where id = auth.uid() and role = 'coach')
);
create policy "Coaches bearbeiten Wettkämpfe" on public.competitions for update using (
  exists (select 1 from public.profiles where id = auth.uid() and role = 'coach')
);
create policy "Coaches löschen Wettkämpfe" on public.competitions for delete using (
  exists (select 1 from public.profiles where id = auth.uid() and role = 'coach')
);

-- 4. Wettkampf-Anmeldungen
create table if not exists public.competition_registrations (
  id uuid default gen_random_uuid() primary key,
  competition_id uuid references public.competitions(id) on delete cascade not null,
  athlete_id uuid references public.profiles(id) on delete cascade not null,
  discipline text,
  notes text,
  registered_at timestamp with time zone default now(),
  unique(competition_id, athlete_id)
);

alter table public.competition_registrations enable row level security;

create policy "Alle sehen Anmeldungen" on public.competition_registrations for select using (true);
create policy "Athleten melden sich an" on public.competition_registrations for insert with check (auth.uid() = athlete_id);
create policy "Athleten bearbeiten eigene Anmeldung" on public.competition_registrations for update using (auth.uid() = athlete_id);
create policy "Athleten löschen eigene Anmeldung" on public.competition_registrations for delete using (auth.uid() = athlete_id);

-- Trigger: Profil automatisch bei Registrierung erstellen
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, name, role, category)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', 'Unbekannt'),
    coalesce(new.raw_user_meta_data->>'role', 'athlete'),
    new.raw_user_meta_data->>'category'
  );
  return new;
end;
$$ language plpgsql security definer;

create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
