-- Create a secure function to handle password reset lookup
-- This function bypasses RLS to allow unauthenticated users to look up security questions

CREATE OR REPLACE FUNCTION get_security_question_by_email(user_email TEXT)
RETURNS TABLE (
  user_id UUID,
  email TEXT,
  security_question TEXT
) 
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    u.id as user_id,
    u.email,
    u.security_question
  FROM public.users u
  WHERE u.email = user_email
  LIMIT 1;
END;
$$;

-- Create a secure function to verify security answer
CREATE OR REPLACE FUNCTION verify_security_answer(user_email TEXT, answer TEXT)
RETURNS TABLE (
  user_id UUID,
  is_correct BOOLEAN
) 
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  stored_answer TEXT;
  found_user_id UUID;
BEGIN
  -- Get the stored answer and user ID
  SELECT u.security_answer, u.id
  INTO stored_answer, found_user_id
  FROM public.users u
  WHERE u.email = user_email
  LIMIT 1;
  
  -- Check if user exists
  IF found_user_id IS NULL THEN
    RETURN QUERY SELECT NULL::UUID, FALSE;
    RETURN;
  END IF;
  
  -- Compare answers (case-insensitive)
  IF LOWER(TRIM(stored_answer)) = LOWER(TRIM(answer)) THEN
    RETURN QUERY SELECT found_user_id, TRUE;
  ELSE
    RETURN QUERY SELECT found_user_id, FALSE;
  END IF;
END;
$$;

-- Create a secure function to set temporary password
-- This updates BOTH the users table AND the auth.users password
CREATE OR REPLACE FUNCTION set_temp_password(user_email TEXT, temp_pass TEXT)
RETURNS BOOLEAN
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  found_user_id UUID;
BEGIN
  -- Find user
  SELECT id INTO found_user_id
  FROM public.users
  WHERE email = user_email
  LIMIT 1;
  
  IF found_user_id IS NULL THEN
    RETURN FALSE;
  END IF;
  
  -- Update temp password in users table (for tracking)
  UPDATE public.users
  SET 
    temp_password = temp_pass,
    temp_password_created_at = NOW(),
    updated_at = NOW()
  WHERE id = found_user_id;
  
  -- Update the actual auth password so user can login
  UPDATE auth.users
  SET 
    encrypted_password = crypt(temp_pass, gen_salt('bf')),
    updated_at = NOW()
  WHERE id = found_user_id;
  
  RETURN TRUE;
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'Error: %', SQLERRM;
    RETURN FALSE;
END;
$$;

-- Grant execute permissions to authenticated and anon users
GRANT EXECUTE ON FUNCTION get_security_question_by_email(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION verify_security_answer(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION set_temp_password(TEXT, TEXT) TO anon, authenticated;
