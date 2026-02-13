-- Fixed Password Reset Functions for Mobile App
-- These functions match exactly what the mobile app expects

-- 1. Function to lookup user and get security question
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
  AND au.email_confirmed_at IS NOT NULL  -- Only confirmed users
  LIMIT 1;
  
  -- Check if user exists and has security question
  IF user_record.id IS NULL THEN
    RETURN NULL;
  END IF;
  
  IF user_record.security_question IS NULL OR user_record.security_question = '' THEN
    RETURN NULL;
  END IF;
  
  -- Return JSON with user info and security question
  SELECT json_build_object(
    'user_id', user_record.id,
    'email', user_record.email,
    'security_question', user_record.security_question
  ) INTO result;
  
  RETURN result;
END;
$$;

-- 2. Function to verify security answer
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
    RETURN FALSE;
  END IF;
  
  -- Compare answers (case-insensitive, trimmed)
  IF LOWER(TRIM(stored_answer)) = LOWER(TRIM(provided_answer)) THEN
    RETURN TRUE;
  ELSE
    RETURN FALSE;
  END IF;
END;
$$;

-- 3. Function to create password recovery request
CREATE OR REPLACE FUNCTION create_password_recovery_request(user_email TEXT, verified BOOLEAN DEFAULT FALSE)
RETURNS BOOLEAN
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  user_record RECORD;
  request_id UUID;
BEGIN
  -- Get user information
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
    RETURN FALSE;
  END IF;
  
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
    user_record.full_name,
    user_record.phone_number,
    user_record.security_question,
    'pending',
    verified,
    NOW()
  );
  
  RETURN TRUE;
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'Error creating password recovery request: %', SQLERRM;
    RETURN FALSE;
END;
$$;

-- Grant execute permissions to anon and authenticated users
GRANT EXECUTE ON FUNCTION lookup_user_security_question(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION verify_security_answer(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION create_password_recovery_request(TEXT, BOOLEAN) TO anon, authenticated;

-- Test the functions (you can run these to verify they work)
-- SELECT lookup_user_security_question('test@example.com');
-- SELECT verify_security_answer('test@example.com', 'test answer');
-- SELECT create_password_recovery_request('test@example.com', true);