-- Fix admin interface access to password_recovery_requests table
-- Run this in Supabase SQL Editor

-- 1. Check current RLS policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
FROM pg_policies
WHERE tablename = 'password_recovery_requests';

-- 2. Drop existing policies that might be blocking access
DROP POLICY IF EXISTS "Service role can do everything" ON password_recovery_requests;
DROP POLICY IF EXISTS "Anyone can create recovery requests" ON password_recovery_requests;
DROP POLICY IF EXISTS "Users can view own requests" ON password_recovery_requests;

-- 3. Create new policies that allow service role full access
CREATE POLICY "Service role full access" ON password_recovery_requests
  FOR ALL 
  TO service_role
  USING (true) 
  WITH CHECK (true);

-- 4. Allow anon users to insert (for mobile app)
CREATE POLICY "Anon can insert requests" ON password_recovery_requests
  FOR INSERT 
  TO anon
  WITH CHECK (true);

-- 5. Allow authenticated users to view their own requests
CREATE POLICY "Users can view own requests" ON password_recovery_requests
  FOR SELECT 
  TO authenticated
  USING (user_id = auth.uid());

-- 6. Test that service role can access the table
-- This should return data if there are any requests
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at
FROM password_recovery_requests
ORDER BY requested_at DESC
LIMIT 5;

-- 7. Insert a test record to verify everything works
INSERT INTO password_recovery_requests (
  user_id,
  user_email,
  full_name,
  phone_number,
  security_question,
  security_answer_verified,
  status,
  requested_at,
  created_at
) VALUES (
  gen_random_uuid(),
  'admin-test@example.com',
  'Admin Test User',
  '+1234567890',
  'What is your favorite color?',
  true,
  'pending',
  NOW(),
  NOW()
) ON CONFLICT DO NOTHING;

-- 8. Verify the test record was created
SELECT COUNT(*) as total_requests FROM password_recovery_requests;

-- 9. Show all requests
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at,
  security_answer_verified
FROM password_recovery_requests
ORDER BY requested_at DESC;