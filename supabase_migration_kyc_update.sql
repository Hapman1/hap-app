-- Migration: Update users table for new KYC fields
-- This migration removes BVN and NIN fields and adds Next of Kin and Bank Account fields

-- Remove old fields (BVN and NIN)
ALTER TABLE public.users DROP COLUMN IF EXISTS bvn;
ALTER TABLE public.users DROP COLUMN IF EXISTS nin;

-- Add Next of Kin fields
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS next_of_kin_name TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS next_of_kin_phone TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS next_of_kin_address TEXT;

-- Add Bank Account fields for ROI payments
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS bank_name TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS account_number TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS account_name TEXT;

-- Add comment to document the changes
COMMENT ON COLUMN public.users.next_of_kin_name IS 'Full name of the user''s next of kin';
COMMENT ON COLUMN public.users.next_of_kin_phone IS 'Phone number of the user''s next of kin';
COMMENT ON COLUMN public.users.next_of_kin_address IS 'Address of the user''s next of kin';
COMMENT ON COLUMN public.users.bank_name IS 'Bank name for receiving weekly ROI payments';
COMMENT ON COLUMN public.users.account_number IS 'Account number for receiving weekly ROI payments';
COMMENT ON COLUMN public.users.account_name IS 'Account holder name for receiving weekly ROI payments';

-- Update the updated_at timestamp for any existing records (optional)
-- UPDATE public.users SET updated_at = NOW() WHERE updated_at IS NOT NULL;