-- CORRECTED PASSWORD RESET FUNCTIONS
-- This matches your existing table structure exactly

-- 1. Drop existing functions to avoid conflicts
DROP FUNCTION IF EXISTS lookup_user_security_question(TEXT);
DROP FUNCTION IF EXISTS verify_security_answer(TEXT, TEXT);
DROP FUNCTION IF EXISTS create_password_recovery_request(TEXT, BOOLEAN);

-- 2. Create the lookup function that mobile app calls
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

-- 3. Create the verify security answer function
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

-- 4. Create the password recovery request function (matching existing table structure)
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
  
  -- Create password recovery request using existing table structure
  INSERT INTO password_recovery_requests (
    id,
    user_id,
    user_email,
    full_name,
    phone_number,
    security_question,
    security_answer_verified,  -- Using existing column name
    status,
    requested_at,
    created_at
  ) VALUES (
    gen_random_uuid(),
    user_record.id,
    user_record.email,
    COALESCE(user_record.full_name, 'Unknown'),
    user_record.phone_number,
    user_record.security_question,
    verified,  -- Maps to security_answer_verified column
    'pending',
    NOW(),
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

-- 5. Grant execute permissions to anon and authenticated users
GRANT EXECUTE ON FUNCTION lookup_user_security_question(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION verify_security_answer(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION create_password_recovery_request(TEXT, BOOLEAN) TO anon, authenticated;

-- 6. Test notification
DO $$
BEGIN
  RAISE NOTICE 'Password reset functions updated to match existing table structure!';
END $$;