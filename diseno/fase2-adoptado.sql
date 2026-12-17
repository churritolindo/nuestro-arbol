-- ============================================================
--  Columna "adoptado" para marcar hijos/as adoptados en la ficha
--  Seguro y reversible. Ejecutar en Supabase > SQL Editor.
--  (parentesco y nacionalidad se incluyen por si aún no estaban)
-- ============================================================

ALTER TABLE miembros ADD COLUMN IF NOT EXISTS adoptado boolean DEFAULT false;
ALTER TABLE miembros ADD COLUMN IF NOT EXISTS parentesco text;
ALTER TABLE miembros ADD COLUMN IF NOT EXISTS nacionalidad text;

-- ---------- DESHACER (solo si alguna vez quieres quitarlo) ----------
-- ALTER TABLE miembros DROP COLUMN IF EXISTS adoptado;
