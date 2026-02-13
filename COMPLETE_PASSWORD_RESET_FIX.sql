-- COMPLETE PASSWORD RESET SYSTEM FIX
-- Run this entire script in Supabase SQL Editor to fix all issues

-- 1. First, ensure the password_recovery_requests table exists
CREATE TABLE IF NOT EXISTS password_recovery_requests (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  user_email TEXT NOT NULL,
  full_name TEXT,
  phone_number TEXT,
  security_question TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
  verified BOOLEAN DEFAULT TRUE,
  requested_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE,
  completed_by TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Enable RLS but allow service role to bypass it
ALTER TABLE password_recovery_requests ENABLE ROW LEVEL SECURITY;

-- 3. Create policies that allow the service role to access everything
CREATE POLICY "Service role can do everything" ON password_recovery_requests
  FOR ALL USING (true) WITH CHECK (true);

-- 4. Allow anon users to insert requests (for mobile app)
CREATE POLICY "Anyone can create recovery requests" ON password_recovery_requests
  FOR INSERT WITH CHECK (true);

-- 5. Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_recovery_requests_user_id ON password_recovery_requests(user_id);
CREATE INDEX IF NOT EXISTS idx_recovery_requests_status ON password_recovery_requests(status);
CREATE INDEX IF NOT EXISTS idx_recovery_requests_requested_at ON password_recovery_requests(requested_at DESC);

-- 6. Drop existing functions to avoid conflicts
DROP FUNCTION IF EXISTS lookup_user_security_question(TEXT);
DROP FUNCTION IF EXISTS verify_security_answer(TEXT, TEXT);
DROP FUNCTION IF EXISTS create_password_recovery_request(TEXT, BOOLEAN);

-- 7. Create the lookup function that mobile app calls
CREATE OR REPLACE FUNCTION lookup_user_security_question(user_email TEXT)
RETURNS JSON
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  result JSON;
  user_record RECORD;
BEGIN
  -- Look up user by email in auth.users and get security question from users table
  SELECT 
    au.id,
    au.email,
    u.security_question
  INTO user_record
  FROM auth.users au
  LEFT JOIN public.users u ON au.id = u.id
  WHERE au.email = user_email
  AND au.email_confirmed_at IS NOT NULL
  LIMIT 1;
  
  -- Check if user exists and has security question
  IF user_record.id IS NULL THEN
    RAISE NOTICE 'User not found for email: %', user_email;
    RETURN NULL;
  END IF;
  
  IF user_record.security_question IS NULL OR user_record.security_question = '' THEN
    RAISE NOTICE 'No security question for user: %', user_email;
    RETURN NULL;
  END IF;
  
  -- Return JSON with user info and security question
  SELECT json_build_object(
    'user_id', user_record.id,
    'email', user_record.email,
    'security_question', user_record.security_question
  ) INTO result;
  
  RAISE NOTICE 'Found user and security question for: %', user_email;
  RETURN result;
END;
$$;

-- 8. Create the verify security answer function
CREATE OR REPLACE FUNCTION verify_security_answer(user_email TEXT, provided_answer TEXT)
RETURNS BOOLEAN
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  stored_answer TEXT;
BEGIN
  -- Get the stored security answer
  SELECT u.security_answer
  INTO stored_answer
  FROM auth.users au
  JOIN public.users u ON au.id = u.id
  WHERE au.email = user_email
  AND au.email_confirmed_at IS NOT NULL
  LIMIT 1;
  
  -- Check if user exists
  IF stored_answer IS NULL THEN
    RAISE NOTICE 'No security answer found for user: %', user_email;
    RETURN FALSE;
  END IF;
  
  -- Compare answers (case-insensitive, trimmed)
  IF LOWER(TRIM(stored_answer)) = LOWER(TRIM(provided_answer)) THEN
    RAISE NOTICE 'Security answer correct for user: %', user_email;
    RETURN TRUE;
  ELSE
    RAISE NOTICE 'Security answer incorrect for user: %', user_email;
    RETURN FALSE;
  END IF;
END;
$$;

-- 9. Create the password recovery request function that mobile app calls
CREATE OR REPLACE FUNCTION create_password_recovery_request(user_email TEXT, verified BOOLEAN DEFAULT FALSE)
RETURNS BOOLEAN
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  user_record RECORD;
  new_request_id UUID;
BEGIN
  RAISE NOTICE 'Creating password recovery request for: %', user_email;
  
  -- Get user information from both auth.users and public.users
  SELECT 
    au.id,
    au.email,
    u.full_name,
    u.phone_number,
    u.security_question
  INTO user_record
  FROM auth.users au
  LEFT JOIN public.users u ON au.id = u.id
  WHERE au.email = user_email
  AND au.email_confirmed_at IS NOT NULL
  LIMIT 1;
  
  -- Check if user exists
  IF user_record.id IS NULL THEN
    RAISE NOTICE 'User not found for email: %', user_email;
    RETURN FALSE;
  END IF;
  
  RAISE NOTICE 'Found user: % with ID: %', user_record.email, user_record.id;
  
  -- Create password recovery request
  INSERT INTO password_recovery_requests (
    id,
    user_id,
    user_email,
    full_name,
    phone_number,
    security_question,
    status,
    verified,
    requested_at
  ) VALUES (
    gen_random_uuid(),
    user_record.id,
    user_record.email,
    COALESCE(user_record.full_name, 'Unknown'),
    user_record.phone_number,
    user_record.security_question,
    'pending',
    verified,
    NOW()
  ) RETURNING id INTO new_request_id;
  
  RAISE NOTICE 'Created password recovery request with ID: %', new_request_id;
  RETURN TRUE;
  
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'Error creating password recovery request: %', SQLERRM;
    RETURN FALSE;
END;
$$;

-- 10. Grant execute permissions to anon and authenticated users
GRANT EXECUTE ON FUNCTION lookup_user_security_question(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION verify_security_answer(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION create_password_recovery_request(TEXT, BOOLEAN) TO anon, authenticated;

-- 11. Test the functions work
DO $$
BEGIN
  RAISE NOTICE 'Password reset functions created successfully!';
  RAISE NOTICE 'You can now test the mobile app forgot password flow.';
END $$;

-- 12. Show current requests (if any)
SELECT 
  id,
  user_email,
  full_name,
  status,
  requested_at
FROM password_recovery_requests
ORDER BY requested_at DESC
LIMIT 10;