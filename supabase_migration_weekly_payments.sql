-- Create weekly_payments table for tracking ROI payments
CREATE TABLE IF NOT EXISTS weekly_payments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    investment_id UUID NOT NULL REFERENCES investments(id) ON DELETE CASCADE,
    week_number INTEGER NOT NULL CHECK (week_number >= 1 AND week_number <= 26),
    amount INTEGER NOT NULL CHECK (amount > 0),
    due_date TIMESTAMP WITH TIME ZONE NOT NULL,
    paid_date TIMESTAMP WITH TIME ZONE,
    is_paid BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Ensure unique week numbers per investment
    UNIQUE(investment_id, week_number)
);

-- Create index for better query performance
CREATE INDEX IF NOT EXISTS idx_weekly_payments_investment_id ON weekly_payments(investment_id);
CREATE INDEX IF NOT EXISTS idx_weekly_payments_is_paid ON weekly_payments(is_paid);
CREATE INDEX IF NOT EXISTS idx_weekly_payments_due_date ON weekly_payments(due_date);

-- Enable RLS (Row Level Security)
ALTER TABLE weekly_payments ENABLE ROW LEVEL SECURITY;

-- Create RLS policy for weekly_payments
CREATE POLICY "Users can view their own weekly payments" ON weekly_payments
    FOR SELECT USING (
        investment_id IN (
            SELECT id FROM investments WHERE user_id = auth.uid()
        )
    );

-- Create policy for admins to manage weekly payments
CREATE POLICY "Admins can manage all weekly payments" ON weekly_payments
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE auth.uid() = id 
            AND raw_user_meta_data->>'role' = 'admin'
        )
    );

-- Function to automatically create weekly payments when investment is activated
CREATE OR REPLACE FUNCTION create_weekly_payments_for_investment()
RETURNS TRIGGER AS $$
BEGIN
    -- Only create weekly payments when status changes to 'active'
    IF NEW.status = 'active' AND (OLD.status IS NULL OR OLD.status != 'active') THEN
        -- Calculate weekly ROI amount (7% of total investment)
        DECLARE
            weekly_amount INTEGER := (NEW.total_amount * 0.07)::INTEGER;
            start_date TIMESTAMP WITH TIME ZONE := COALESCE(NEW.confirmed_at, NOW());
        BEGIN
            -- Create 26 weekly payment records
            FOR i IN 1..26 LOOP
                INSERT INTO weekly_payments (
                    investment_id,
                    week_number,
                    amount,
                    due_date
                ) VALUES (
                    NEW.id,
                    i,
                    weekly_amount,
                    start_date + (i * INTERVAL '1 week')
                );
            END LOOP;
        END;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically create weekly payments
DROP TRIGGER IF EXISTS trigger_create_weekly_payments ON investments;
CREATE TRIGGER trigger_create_weekly_payments
    AFTER INSERT OR UPDATE ON investments
    FOR EACH ROW
    EXECUTE FUNCTION create_weekly_payments_for_investment();

-- Function to update investment total_roi_earned when weekly payments are marked as paid
CREATE OR REPLACE FUNCTION update_investment_total_earned()
RETURNS TRIGGER AS $$
BEGIN
    -- Update the investment's total earned amount
    UPDATE investments 
    SET updated_at = NOW()
    WHERE id = NEW.investment_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to update investment when weekly payment is updated
DROP TRIGGER IF EXISTS trigger_update_investment_earned ON weekly_payments;
CREATE TRIGGER trigger_update_investment_earned
    AFTER UPDATE ON weekly_payments
    FOR EACH ROW
    WHEN (OLD.is_paid IS DISTINCT FROM NEW.is_paid)
    EXECUTE FUNCTION update_investment_total_earned();

-- Sample data for testing (optional - remove in production)
-- This will create some sample weekly payments for existing active investments
/*
INSERT INTO weekly_payments (investment_id, week_number, amount, due_date, paid_date, is_paid)
SELECT 
    i.id,
    generate_series(1, 5) as week_number,
    (i.total_amount * 0.07)::INTEGER as amount,
    i.confirmed_at + (generate_series(1, 5) * INTERVAL '1 week') as due_date,
    i.confirmed_at + (generate_series(1, 5) * INTERVAL '1 week') as paid_date,
    true as is_paid
FROM investments i 
WHERE i.status = 'active' 
AND NOT EXISTS (SELECT 1 FROM weekly_payments wp WHERE wp.investment_id = i.id)
LIMIT 3; -- Only for first 3 active investments for testing
*/