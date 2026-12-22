-- Pre-inscripciones TB7s 2027
-- Correr una sola vez en Supabase → SQL Editor → New query → Run.
-- Cualquiera (sin login) puede dejar sus datos; solo los admins los ven y los borran.

create table if not exists public.preinsc (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  nombre text not null check (char_length(btrim(nombre)) between 2 and 80),
  telefono text not null check (char_length(btrim(telefono)) between 6 and 30),
  deporte text not null check (deporte in ('rugby', 'hockey', 'futbol')),
  club text check (club is null or char_length(club) <= 80),
  constraint preinsc_club_rugby check (deporte <> 'rugby' or char_length(btrim(coalesce(club, ''))) >= 2)
);

alter table public.preinsc enable row level security;

drop policy if exists "preinsc: cualquiera deja sus datos" on public.preinsc;
create policy "preinsc: cualquiera deja sus datos" on public.preinsc
  for insert to anon, authenticated with check (true);

drop policy if exists "preinsc: admin ve" on public.preinsc;
create policy "preinsc: admin ve" on public.preinsc
  for select to authenticated using (public.is_admin());

drop policy if exists "preinsc: admin borra" on public.preinsc;
create policy "preinsc: admin borra" on public.preinsc
  for delete to authenticated using (public.is_admin());

grant insert on public.preinsc to anon, authenticated;
grant select, delete on public.preinsc to authenticated;
