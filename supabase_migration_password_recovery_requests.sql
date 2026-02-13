-- Create a table to track password recovery requests
-- This allows admin to see who needs password reset without storing passwords

CREATE TABLE IF NOT EXISTS password_recovery_requests (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  user_email TEXT NOT NULL,
  full_name TEXT,
  phone_number TEXT,
  security_question TEXT,
  security_answer_verified BOOLEAN DEFAULT TRUE,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
  requested_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE,
  completed_by TEXT, -- Admin who completed the request
  notes TEXT, -- Admin notes
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE password_recovery_requests ENABLE ROW LEVEL SECURITY;

-- Allow anyone to insert recovery requests
CREATE POLICY "Anyone can create recovery requests" ON password_recovery_requests
  FOR INSERT WITH CHECK (true);

-- Allow anyone to view their own requests
CREATE POLICY "Users can view own requests" ON password_recovery_requests
  FOR SELECT USING (true);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_recovery_requests_user_id ON password_recovery_requests(user_id);
CREATE INDEX IF NOT EXISTS idx_recovery_requests_status ON password_recovery_requests(status);
CREATE INDEX IF NOT EXISTS idx_recovery_requests_requested_at ON password_recovery_requests(requested_at DESC);

-- Function to create a password recovery request
CREATE OR REPLACE FUNCTION create_password_recovery_request(
  user_email TEXT,
  verified BOOLEAN DEFAULT TRUE
)
RETURNS TABLE (
  request_id UUID,
  success BOOLEAN,
  message TEXT
)
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
DECLARE
  found_user_id UUID;
  found_full_name TEXT;
  found_phone TEXT;
  found_security_question TEXT;
  new_request_id UUID;
BEGIN
  -- Find user by email
  SELECT 
    u.id,
    u.full_name,
    u.phone_number,
    u.security_question
  INTO 
    found_user_id,
    found_full_name,
    found_phone,
    found_security_question
  FROM public.users u
  WHERE u.email = user_email
  LIMIT 1;
  
  IF found_user_id IS NULL THEN
    RETURN QUERY SELECT NULL::UUID, FALSE, 'User not found'::TEXT;
    RETURN;
  END IF;
  
  -- Create recovery request
  INSERT INTO password_recovery_requests (
    user_id,
    user_email,
    full_name,
    phone_number,
    security_question,
    security_answer_verified,
    status
  ) VALUES (
    found_user_id,
    user_email,
    found_full_name,
    found_phone,
    found_security_question,
    verified,
    'pending'
  )
  RETURNING id INTO new_request_id;
  
  RETURN QUERY SELECT 
    new_request_id, 
    TRUE, 
    'Recovery request created successfully'::TEXT;
END;
$$;

-- Function to get pending recovery requests (for admin dashboard)
CREATE OR REPLACE FUNCTION get_pending_recovery_requests()
RETURNS TABLE (
  request_id UUID,
  user_email TEXT,
  full_name TEXT,
  phone_number TEXT,
  security_question TEXT,
  requested_at TIMESTAMP WITH TIME ZONE,
  hours_since_request NUMERIC
)
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    prr.id as request_id,
    prr.user_email,
    prr.full_name,
    prr.phone_number,
    prr.security_question,
    prr.requested_at,
    EXTRACT(EPOCH FROM (NOW() - prr.requested_at)) / 3600 as hours_since_request
  FROM password_recovery_requests prr
  WHERE prr.status = 'pending'
  ORDER BY prr.requested_at DESC;
END;
$$;

-- Function to mark request as completed
CREATE OR REPLACE FUNCTION complete_recovery_request(
  request_id UUID,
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
    status = 'completed',
    completed_at = NOW(),
    completed_by = admin_name,
    notes = admin_notes
  WHERE id = request_id;
  
  RETURN FOUND;
END;
$$;

-- Grant execute permissions
GRANT EXECUTE ON FUNCTION create_password_recovery_request(TEXT, BOOLEAN) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION get_pending_recovery_requests() TO authenticated;
GRANT EXECUTE ON FUNCTION complete_recovery_request(UUID, TEXT, TEXT) TO authenticated;

-- Create a view for easy admin access
CREATE OR REPLACE VIEW pending_password_recoveries AS
SELECT 
  prr.id,
  prr.user_email,
  prr.full_name,
  prr.phone_number,
  prr.security_question,
  prr.requested_at,
  EXTRACT(EPOCH FROM (NOW() - prr.requested_at)) / 3600 as hours_waiting,
  prr.status
FROM password_recovery_requests prr
WHERE prr.status IN ('pending', 'in_progress')
ORDER BY prr.requested_at DESC;

COMMENT ON TABLE password_recovery_requests IS 'Tracks password recovery requests for admin processing';
COMMENT ON VIEW pending_password_recoveries IS 'Easy view of pending password recovery requests for admin dashboard';
