-- ============================================================
--  NUESTRO ÁRBOL · Fase 3 · Borrar cuenta completo + solo el dueño borra fichas
--  Pegar entero en Supabase > SQL Editor > New query > Run.
--  Seguro: no borra datos de nadie al ejecutarlo. Tiene sección DESHACER al final.
-- ============================================================

-- 1) FICHAS: los familiares pueden AÑADIR y EDITAR, pero solo el DUEÑO puede BORRAR
drop policy if exists mi_escribir_colab on miembros;
drop policy if exists mi_insertar_colab on miembros;
drop policy if exists mi_editar_colab  on miembros;
drop policy if exists mi_borrar_dueno  on miembros;

create policy mi_insertar_colab on miembros for insert to authenticated
  with check ( es_colaborador(arbol_id) );

create policy mi_editar_colab on miembros for update to authenticated
  using ( es_colaborador(arbol_id) )
  with check ( es_colaborador(arbol_id) );

create policy mi_borrar_dueno on miembros for delete to authenticated
  using ( es_dueno(arbol_id) );

-- 2) Cada persona puede SALIRSE de los árboles a los que se unió con un código
drop policy if exists am_borrar_propia on arbol_miembros;
create policy am_borrar_propia on arbol_miembros for delete to authenticated
  using ( user_id = auth.uid() );

-- 3) BORRAR MI CUENTA de verdad (la cuenta de acceso con el correo)
--    Solo puede borrarse a sí mismo (usa auth.uid()); nadie puede borrar a otro.
create or replace function public.borrar_mi_usuario() returns void
  language plpgsql security definer set search_path = public, auth as $$
declare u uuid := auth.uid();
begin
  if u is null then raise exception 'sin sesion'; end if;

  -- sus recuerdos «solo yo» en árboles de otros: solo los veía él, se borran
  begin delete from public.contenido where subido_por = u and coalesce(solo_autor,false); exception when others then null; end;
  -- el resto de recuerdos que subió a árboles de otros se quedan en esa familia, sin su usuario
  begin update public.contenido set subido_por = null where subido_por = u; exception when others then null; end;

  delete from public.arbol_miembros where user_id = u;
  begin delete from public.invitaciones where creado_por = u; exception when others then null; end;
  begin delete from public.traspasos    where creado_por = u; exception when others then null; end;
  begin delete from public.arboles      where dueno = u;      exception when others then null; end;

  delete from auth.users where id = u;
end $$;

revoke all on function public.borrar_mi_usuario() from public, anon;
grant execute on function public.borrar_mi_usuario() to authenticated;

-- ============================================================
--  ⏪ DESHACER (solo si quieres volver a como estaba)
-- ============================================================
-- drop function if exists public.borrar_mi_usuario();
-- drop policy if exists am_borrar_propia on arbol_miembros;
-- drop policy if exists mi_insertar_colab on miembros;
-- drop policy if exists mi_editar_colab  on miembros;
-- drop policy if exists mi_borrar_dueno  on miembros;
-- create policy mi_escribir_colab on miembros for all
--   using ( es_colaborador(arbol_id) ) with check ( es_colaborador(arbol_id) );
