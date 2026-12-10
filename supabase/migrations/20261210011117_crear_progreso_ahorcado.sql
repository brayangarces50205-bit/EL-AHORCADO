begin;

create table public.progreso_ahorcado (
    usuario_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
    nombre_libro text not null check (char_length(btrim(nombre_libro)) between 1 and 35),
    fichas_recuperadas text[] not null default '{}'::text[],
    ronda jsonb not null default '{}'::jsonb check (jsonb_typeof(ronda) = 'object'),
    actualizado_en timestamptz not null default now()
);

alter table public.progreso_ahorcado enable row level security;

revoke all on table public.progreso_ahorcado from anon, authenticated;
grant select, insert, update on table public.progreso_ahorcado to authenticated;

create policy progreso_propio_lectura on public.progreso_ahorcado
    for select to authenticated using ((select auth.uid()) = usuario_id);

create policy progreso_propio_creacion on public.progreso_ahorcado
    for insert to authenticated with check ((select auth.uid()) = usuario_id);

create policy progreso_propio_actualizacion on public.progreso_ahorcado
    for update to authenticated using ((select auth.uid()) = usuario_id)
    with check ((select auth.uid()) = usuario_id);

commit;
