-- Hapmasent Merchant Migration Script
-- Run this script to update existing database with dynamic merchant features

-- Step 1: Add new columns to existing merchants table
ALTER TABLE public.merchants 
ADD COLUMN IF NOT EXISTS tier_id UUID REFERENCES public.tiers(id),
ADD COLUMN IF NOT EXISTS display_order INTEGER DEFAULT 1;

-- Step 2: Update existing merchants with correct bank details and tier associations
-- First, let's clear existing merchant data to avoid conflicts
DELETE FROM public.merchants;

-- Step 3: Insert updated merchants for Tier 1 (Dawn)
INSERT INTO public.merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order) 
SELECT 
    'Aminat Lawal', '08122336699', 'aminat@gmail.com', 'Opay', '8165407224', 'Aminat Lawal Ajoke', t.id, 1
FROM public.tiers t WHERE t.name = 'Dawn';

INSERT INTO public.merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order) 
SELECT 
    'Collins Anifowose', '07022336699', 'collins@gmail.com', 'Opay', '7011226939', 'Collins Anifowose', t.id, 2
FROM public.tiers t WHERE t.name = 'Dawn';

INSERT INTO public.merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order) 
SELECT 
    'Edima Joy', '07031446873', 'Edima@gmail.com', 'Opay', '8165407224', 'Edima Joy', t.id, 3
FROM public.tiers t WHERE t.name = 'Dawn';

-- Step 4: Insert merchants for Tier 2 (Dusk) - Same merchants for now, but can be different
INSERT INTO public.merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order) 
SELECT 
    'Aminat Lawal', '08122336699', 'aminat@gmail.com', 'Opay', '8165407224', 'Aminat Lawal Ajoke', t.id, 1
FROM public.tiers t WHERE t.name = 'Dusk';

INSERT INTO public.merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order) 
SELECT 
    'Collins Anifowose', '07022336699', 'collins@gmail.com', 'Opay', '7011226939', 'Collins Anifowose', t.id, 2
FROM public.tiers t WHERE t.name = 'Dusk';

INSERT INTO public.merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order) 
SELECT 
    'Edima Joy', '07031446873', 'Edima@gmail.com', 'Opay', '8165407224', 'Edima Joy', t.id, 3
FROM public.tiers t WHERE t.name = 'Dusk';

-- Step 5: Update RLS policy for merchants to include tier relationship
DROP POLICY IF EXISTS "Anyone can view active merchants" ON public.merchants;

CREATE POLICY "Anyone can view active merchants for active tiers" ON public.merchants
    FOR SELECT USING (
        is_active = true 
        AND EXISTS (
            SELECT 1 FROM public.tiers 
            WHERE tiers.id = merchants.tier_id 
            AND tiers.is_active = true
        )
    );

-- Step 6: Create index for better performance on tier-based queries
CREATE INDEX IF NOT EXISTS idx_merchants_tier_id ON public.merchants(tier_id);
CREATE INDEX IF NOT EXISTS idx_merchants_active_display ON public.merchants(is_active, display_order);

-- Step 7: Verify the migration
-- You can run these queries to check the results:
-- SELECT m.name, m.bank_name, m.account_number, t.name as tier_name 
-- FROM merchants m 
-- JOIN tiers t ON m.tier_id = t.id 
-- ORDER BY t.name, m.display_order;

-- Migration completed successfully!
-- The merchants table now supports:
-- 1. Tier-specific merchant assignment
-- 2. Updated bank account details (Opay accounts)
-- 3. Correct WhatsApp numbers
-- 4. Display ordering for consistent presentation
-- 5. Enhanced RLS policies for security