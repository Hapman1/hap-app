-- Add security question fields to users table for password reset
-- Run this in your Supabase SQL Editor

ALTER TABLE users 
ADD COLUMN IF NOT EXISTS security_question TEXT,
ADD COLUMN IF NOT EXISTS security_answer TEXT,
ADD COLUMN IF NOT EXISTS temp_password TEXT,
ADD COLUMN IF NOT EXISTS temp_password_created_at TIMESTAMP WITH TIME ZONE;

-- Add comments
COMMENT ON COLUMN users.security_question IS 'Security question for password reset';
COMMENT ON COLUMN users.security_answer IS 'Answer to security question (stored in lowercase)';
COMMENT ON COLUMN users.temp_password IS 'Temporary password for account recovery';
COMMENT ON COLUMN users.temp_password_created_at IS 'When the temporary password was created';

-- Add RLS policy to allow reading security questions for password reset
-- This allows unauthenticated users to read email and security_question for password reset
CREATE POLICY IF NOT EXISTS "Allow reading security questions for password reset" 
ON users FOR SELECT 
USING (true);

-- Add RLS policy to allow updating temp_password for password reset
CREATE POLICY IF NOT EXISTS "Allow updating temp password for password reset" 
ON users FOR UPDATE 
USING (true)
WITH CHECK (true);

-- Optional: Add some default security questions as a reference
-- Users can choose from these or create their own
CREATE TABLE IF NOT EXISTS security_questions (
  id SERIAL PRIMARY KEY,
  question TEXT NOT NULL UNIQUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

INSERT INTO security_questions (question) VALUES
  ('What is your mother''s maiden name?'),
  ('What was the name of your first pet?'),
  ('What city were you born in?'),
  ('What is your favorite color?'),
  ('What was your childhood nickname?'),
  ('What is the name of your favorite teacher?'),
  ('What street did you grow up on?'),
  ('What is your favorite food?')
ON CONFLICT (question) DO NOTHING;
