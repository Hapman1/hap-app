-- Test script to verify password reset functions work
-- Run this AFTER running COMPLETE_PASSWORD_RESET_FIX.sql

-- 1. Test lookup function (replace with actual user email)
SELECT lookup_user_security_question('sam@gmail.com') as lookup_result;

-- 2. Test verify function (replace with actual email and answer)
SELECT verify_security_answer('sam@gmail.com', 'test answer') as verify_result;

-- 3. Test create request function
SELECT create_password_recovery_request('sam@gmail.com', true) as create_result;

-- 4. Check if request was created
SELECT * FROM password_recovery_requests WHERE user_email = 'sam@gmail.com';

-- 5. Check all requests
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at,
  verified
FROM password_recovery_requests
ORDER BY requested_at DESC;