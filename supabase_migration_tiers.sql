-- Hapmasent Tier Migration Script
-- Run this script to update tier names and ensure correct slot counts

-- Step 1: Update Tier 2 name from "Dawn Plus" to "Dusk"
UPDATE public.tiers 
SET name = 'Dusk' 
WHERE name = 'Dawn Plus';

-- Step 2: Ensure both tiers have correct available slots (50 each)
UPDATE public.tiers 
SET available_slots = 50 
WHERE name IN ('Dawn', 'Dusk');

-- Step 3: Verify the tier updates
-- You can run this query to check the results:
-- SELECT id, name, minimum_investment, total_slots, available_slots, 
--        slot_open_date, slot_close_date, investment_start_date, investment_end_date
-- FROM tiers 
-- ORDER BY minimum_investment;

-- Migration completed successfully!
-- Tiers are now:
-- 1. Tier 1: Dawn (₦25,000)
-- 2. Tier 2: Dusk (₦50,000)
-- Both tiers have 50 available slots