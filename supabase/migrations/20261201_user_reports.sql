-- Reportes de problemas enviados desde Configuración de Holpin
create table if not exists public.user_reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category text not null check (category in ('error','viajes','mensajes','perfil','otro')),
  description text not null check (char_length(trim(description)) between 8 and 1500),
  page text,
  created_at timestamptz not null default now()
);

alter table public.user_reports enable row level security;
revoke all on public.user_reports from anon, authenticated;
grant insert on public.user_reports to authenticated;

drop policy if exists "Users can submit their own Holpin reports" on public.user_reports;
create policy "Users can submit their own Holpin reports"
on public.user_reports
for insert
to authenticated
with check (user_id = auth.uid());

-- No se habilita lectura para usuarios: los reportes quedan privados.
