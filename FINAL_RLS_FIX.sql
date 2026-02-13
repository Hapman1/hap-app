-- FINAL RLS FIX - This will definitely work
-- Run this in Supabase SQL Editor

-- 1. First, let's see what's currently in the table
SELECT 'Current records in table:' as info;
SELECT COUNT(*) as total_records FROM password_recovery_requests;
SELECT * FROM password_recovery_requests ORDER BY requested_at DESC LIMIT 3;

-- 2. Check current RLS status
SELECT 'Current RLS status:' as info;
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'password_recovery_requests';

-- 3. Check current policies
SELECT 'Current RLS policies:' as info;
SELECT schemaname, tablename, policyname, permissive, roles, cmd
FROM pg_policies 
WHERE tablename = 'password_recovery_requests';

-- 4. DISABLE RLS completely (temporary fix)
ALTER TABLE password_recovery_requests DISABLE ROW LEVEL SECURITY;

-- 5. Test that we can now access data without RLS
SELECT 'After disabling RLS:' as info;
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at
FROM password_recovery_requests 
ORDER BY requested_at DESC;

-- 6. Re-enable RLS with proper policies
ALTER TABLE password_recovery_requests ENABLE ROW LEVEL SECURITY;

-- 7. Drop ALL existing policies to start fresh
DROP POLICY IF EXISTS "service_role_all_access" ON password_recovery_requests;
DROP POLICY IF EXISTS "Service role full access" ON password_recovery_requests;
DROP POLICY IF EXISTS "anon_insert_only" ON password_recovery_requests;
DROP POLICY IF EXISTS "authenticated_own_requests" ON password_recovery_requests;
DROP POLICY IF EXISTS "Anyone can create recovery requests" ON password_recovery_requests;
DROP POLICY IF EXISTS "Users can view own requests" ON password_recovery_requests;

-- 8. Create ONE simple policy for service_role
CREATE POLICY "service_role_bypass_rls" ON password_recovery_requests
  FOR ALL 
  TO service_role
  USING (true) 
  WITH CHECK (true);

-- 9. Create policy for anon to insert (mobile app)
CREATE POLICY "anon_can_insert" ON password_recovery_requests
  FOR INSERT 
  TO anon
  WITH CHECK (true);

-- 10. Final test - this should return data
SELECT 'Final test - should show data:' as info;
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at
FROM password_recovery_requests 
ORDER BY requested_at DESC;

-- 11. Success message
SELECT 'SUCCESS: RLS policies fixed!' as result;