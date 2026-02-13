-- Diagnostic script to check admin interface issues
-- Run this in Supabase SQL Editor

-- 1. Check if password_recovery_requests table exists
SELECT 
  table_name,
  table_schema
FROM information_schema.tables 
WHERE table_name = 'password_recovery_requests';

-- 2. If table exists, check its structure
SELECT 
  column_name,
  data_type,
  is_nullable,
  column_default
FROM information_schema.columns
WHERE table_name = 'password_recovery_requests'
AND table_schema = 'public'
ORDER BY ordinal_position;

-- 3. Check RLS status
SELECT 
  schemaname,
  tablename,
  rowsecurity
FROM pg_tables
WHERE tablename = 'password_recovery_requests';

-- 4. Check RLS policies
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual
FROM pg_policies
WHERE tablename = 'password_recovery_requests';

-- 5. Count records in table (if it exists)
SELECT COUNT(*) as total_records 
FROM password_recovery_requests;

-- 6. Show sample records (if any exist)
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at
FROM password_recovery_requests
ORDER BY requested_at DESC
LIMIT 5;

-- 7. Test service role access by creating a test record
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
  'diagnostic-test@example.com',
  'Diagnostic Test User',
  '+1234567890',
  'What is 2+2?',
  true,
  'pending',
  NOW(),
  NOW()
) 
ON CONFLICT (id) DO NOTHING
RETURNING id, user_email, status;

-- 8. Final count after test insert
SELECT COUNT(*) as final_count 
FROM password_recovery_requests;