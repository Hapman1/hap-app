-- Corrected test script that matches your existing table structure
-- Run this AFTER running FIXED_PASSWORD_RESET_FUNCTIONS.sql

-- 1. Test lookup function (replace with actual user email)
SELECT lookup_user_security_question('sam@gmail.com') as lookup_result;

-- 2. Test verify function (replace with actual email and answer)
SELECT verify_security_answer('sam@gmail.com', 'test answer') as verify_result;

-- 3. Test create request function
SELECT create_password_recovery_request('sam@gmail.com', true) as create_result;

-- 4. Check if request was created
SELECT * FROM password_recovery_requests WHERE user_email = 'sam@gmail.com';

-- 5. Check all requests (using correct column names)
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at,
  security_answer_verified  -- Correct column name
FROM password_recovery_requests
ORDER BY requested_at DESC;

-- 6. Check table structure to verify columns
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'password_recovery_requests'
AND table_schema = 'public'
ORDER BY ordinal_position;