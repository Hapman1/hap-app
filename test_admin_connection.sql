-- Test SQL to verify admin interface connection
-- Run this in Supabase SQL Editor to test

-- 1. Check if password_recovery_requests table exists
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name = 'password_recovery_requests';

-- 2. If table exists, check its structure
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'password_recovery_requests'
AND table_schema = 'public'
ORDER BY ordinal_position;

-- 3. Check RLS policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
FROM pg_policies
WHERE tablename = 'password_recovery_requests';

-- 4. Insert a test record (if table exists)
INSERT INTO password_recovery_requests (
  user_id,
  user_email,
  full_name,
  phone_number,
  security_question,
  status
) VALUES (
  gen_random_uuid(),
  'test@example.com',
  'Test User',
  '+1234567890',
  'What is your favorite color?',
  'pending'
) ON CONFLICT DO NOTHING;

-- 5. Check if we can query the table
SELECT COUNT(*) as total_requests FROM password_recovery_requests;

-- 6. Show recent requests
SELECT * FROM password_recovery_requests 
ORDER BY requested_at DESC 
LIMIT 5;