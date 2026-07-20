/*
# Update todos policies for public access (no auth)

1. Security Changes
- Drop existing authenticated-only policies
- Add new policies allowing anon + authenticated access
- This makes the app work without requiring sign-in

2. Notes
- Data is intentionally shared/public (single-tenant app)
- All users can CRUD all todos
*/

DROP POLICY IF EXISTS "select_own_todos" ON todos;
DROP POLICY IF EXISTS "insert_own_todos" ON todos;
DROP POLICY IF EXISTS "update_own_todos" ON todos;
DROP POLICY IF EXISTS "delete_own_todos" ON todos;

DROP POLICY IF EXISTS "anon_select_todos" ON todos;
CREATE POLICY "anon_select_todos" ON todos FOR SELECT
  TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "anon_insert_todos" ON todos;
CREATE POLICY "anon_insert_todos" ON todos FOR INSERT
  TO anon, authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "anon_update_todos" ON todos;
CREATE POLICY "anon_update_todos" ON todos FOR UPDATE
  TO anon, authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "anon_delete_todos" ON todos;
CREATE POLICY "anon_delete_todos" ON todos FOR DELETE
  TO anon, authenticated USING (true);

-- Make user_id nullable since we won't have auth
ALTER TABLE todos ALTER COLUMN user_id DROP NOT NULL;
ALTER TABLE todos ALTER COLUMN user_id DROP DEFAULT;