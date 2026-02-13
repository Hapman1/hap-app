-- Fix RLS policies to allow service role access
-- Run this in Supabase SQL Editor

-- 1. Drop all existing policies
DROP POLICY IF EXISTS "Service role full access" ON password_recovery_requests;
DROP POLICY IF EXISTS "Service role can do everything" ON password_recovery_requests;
DROP POLICY IF EXISTS "Anon can insert requests" ON password_recovery_requests;
DROP POLICY IF EXISTS "Anyone can create recovery requests" ON password_recovery_requests;
DROP POLICY IF EXISTS "Users can view own requests" ON password_recovery_requests;

-- 2. Disable RLS temporarily to test
ALTER TABLE password_recovery_requests DISABLE ROW LEVEL SECURITY;

-- 3. Test that we can now access the data
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at
FROM password_recovery_requests
ORDER BY requested_at DESC;

-- 4. Re-enable RLS with proper policies
ALTER TABLE password_recovery_requests ENABLE ROW LEVEL SECURITY;

-- 5. Create a policy that allows service_role to do everything
CREATE POLICY "service_role_all_access" ON password_recovery_requests
  FOR ALL 
  TO service_role
  USING (true) 
  WITH CHECK (true);

-- 6. Allow anon users to insert (for mobile app)
CREATE POLICY "anon_insert_only" ON password_recovery_requests
  FOR INSERT 
  TO anon
  WITH CHECK (true);

-- 7. Allow authenticated users to view their own requests
CREATE POLICY "authenticated_own_requests" ON password_recovery_requests
  FOR SELECT 
  TO authenticated
  USING (user_id = auth.uid());

-- 8. Test final access
SELECT 
  'SUCCESS: Service role can access data' as result,
  COUNT(*) as record_count
FROM password_recovery_requests;