-- Create admin functions that bypass RLS
-- Run this in Supabase SQL Editor

-- Function to get all password recovery requests (bypasses RLS)
CREATE OR REPLACE FUNCTION get_all_password_requests()
RETURNS TABLE (
  id UUID,
  user_email TEXT,
  full_name TEXT,
  phone_number TEXT,
  security_question TEXT,
  status TEXT,
  requested_at TIMESTAMP WITH TIME ZONE,
  completed_at TIMESTAMP WITH TIME ZONE,
  completed_by TEXT
)
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    prr.id,
    prr.user_email,
    prr.full_name,
    prr.phone_number,
    prr.security_question,
    prr.status,
    prr.requested_at,
    prr.completed_at,
    prr.completed_by
  FROM password_recovery_requests prr
  ORDER BY prr.requested_at DESC;
END;
$$;

-- Function to get request by ID (bypasses RLS)
CREATE OR REPLACE FUNCTION get_password_request_by_id(request_id UUID)
RETURNS TABLE (
  id UUID,
  user_id UUID,
  user_email TEXT,
  full_name TEXT,
  phone_number TEXT,
  security_question TEXT,
  status TEXT,
  requested_at TIMESTAMP WITH TIME ZONE,
  completed_at TIMESTAMP WITH TIME ZONE,
  completed_by TEXT
)
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGINks
  RETURN QUERY
  SELECT 
    prr.id,
    prr.user_id,
    prr.user_email,
    prr.full_name,
    prr.phone_number,
    prr.security_question,
    prr.status,
    prr.requested_at,
    prr.completed_at,
    prr.completed_by
  FROM password_recovery_requests prr
  WHERE prr.id = request_id;
END;
$$;

-- Function to update request status (bypasses RLS)
CREATE OR REPLACE FUNCTION update_request_status(
  request_id UUID,
  new_status TEXT,
  admin_name TEXT DEFAULT 'Admin',
  admin_notes TEXT DEFAULT NULL
)
RETURNS BOOLEAN
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE password_recovery_requests
  SET 
    status = new_status,
    completed_at = CASE WHEN new_status = 'completed' THEN NOW() ELSE completed_at END,
    completed_by = CASE WHEN new_status = 'completed' THEN admin_name ELSE completed_by END,
    notes = COALESCE(admin_notes, notes)
  WHERE id = request_id;
  
  RETURN FOUND;
END;
$$;

-- Grant execute permissions
GRANT EXECUTE ON FUNCTION get_all_password_requests() TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION get_password_request_by_id(UUID) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION update_request_status(UUID, TEXT, TEXT, TEXT) TO anon, authenticated, service_role;

-- Test the functions
SELECT 'Testing admin functions:' as info;
SELECT * FROM get_all_password_requests();
SELECT 'Functions created successfully!' as result;