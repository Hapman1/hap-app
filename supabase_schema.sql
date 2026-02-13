-- Hapmasent Investment App Database Schema

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
    id UUID REFERENCES auth.users(id) PRIMARY KEY,
    email TEXT NOT NULL,
    full_name TEXT,
    phone_number TEXT,
    address TEXT,
    -- Next of Kin Information
    next_of_kin_name TEXT,
    next_of_kin_phone TEXT,
    next_of_kin_address TEXT,
    -- Bank Account Details for ROI payments
    bank_name TEXT,
    account_number TEXT,
    account_name TEXT,
    is_kyc_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Investment tiers table
CREATE TABLE public.tiers (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    minimum_investment INTEGER NOT NULL,
    total_slots INTEGER NOT NULL,
    max_slots_per_user INTEGER NOT NULL,
    slot_open_date TIMESTAMP WITH TIME ZONE NOT NULL,
    slot_close_date TIMESTAMP WITH TIME ZONE NOT NULL,
    investment_start_date TIMESTAMP WITH TIME ZONE NOT NULL,
    investment_end_date TIMESTAMP WITH TIME ZONE NOT NULL,
    payment_date TIMESTAMP WITH TIME ZONE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    available_slots INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Merchants table
CREATE TABLE public.merchants (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    whatsapp_number TEXT NOT NULL,
    email TEXT NOT NULL,
    bank_name TEXT NOT NULL,
    account_number TEXT NOT NULL,
    account_name TEXT NOT NULL,
    tier_id UUID REFERENCES public.tiers(id), -- Link merchants to specific tiers
    is_active BOOLEAN DEFAULT TRUE,
    display_order INTEGER DEFAULT 1, -- For ordering merchants within a tier
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Investments table
CREATE TABLE public.investments (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    tier_id UUID REFERENCES public.tiers(id) NOT NULL,
    merchant_id UUID REFERENCES public.merchants(id) NOT NULL,
    number_of_slots INTEGER NOT NULL,
    total_amount INTEGER NOT NULL,
    payment_reference TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'completed', 'cancelled')),
    payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'confirmed', 'failed')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    confirmed_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE
);

-- Weekly payments table
CREATE TABLE public.weekly_payments (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    investment_id UUID REFERENCES public.investments(id) NOT NULL,
    week_number INTEGER NOT NULL,
    amount INTEGER NOT NULL,
    due_date TIMESTAMP WITH TIME ZONE NOT NULL,
    paid_date TIMESTAMP WITH TIME ZONE,
    is_paid BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert initial merchants for Tier 1 (Dawn)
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

-- Insert initial merchants for Tier 2 (Dusk) - Same merchants for now, but can be different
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

-- Insert initial tiers
INSERT INTO public.tiers (name, minimum_investment, total_slots, max_slots_per_user, slot_open_date, slot_close_date, investment_start_date, investment_end_date, payment_date, available_slots) VALUES
('Dawn', 25000, 50, 5, '2026-02-12 00:00:00+00', '2026-03-01 23:59:59+00', '2026-03-01 00:00:00+00', '2026-08-30 23:59:59+00', '2026-08-31 00:00:00+00', 50),
('Dusk', 50000, 50, 5, '2026-04-15 00:00:00+00', '2026-04-30 23:59:59+00', '2026-05-01 00:00:00+00', '2026-11-30 23:59:59+00', '2026-11-30 00:00:00+00', 50);

-- Row Level Security (RLS) policies

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.merchants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.investments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.weekly_payments ENABLE ROW LEVEL SECURITY;

-- Users can only see and update their own data
CREATE POLICY "Users can view own profile" ON public.users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON public.users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Everyone can view active tiers
CREATE POLICY "Anyone can view active tiers" ON public.tiers
    FOR SELECT USING (is_active = true);

-- Everyone can view active merchants for active tiers
CREATE POLICY "Anyone can view active merchants for active tiers" ON public.merchants
    FOR SELECT USING (
        is_active = true 
        AND EXISTS (
            SELECT 1 FROM public.tiers 
            WHERE tiers.id = merchants.tier_id 
            AND tiers.is_active = true
        )
    );

-- Users can only see their own investments
CREATE POLICY "Users can view own investments" ON public.investments
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own investments" ON public.investments
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Users can only see their own weekly payments
CREATE POLICY "Users can view own weekly payments" ON public.weekly_payments
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.investments 
            WHERE investments.id = weekly_payments.investment_id 
            AND investments.user_id = auth.uid()
        )
    );

-- Functions and triggers

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for users table
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to generate weekly payments when investment is confirmed
CREATE OR REPLACE FUNCTION generate_weekly_payments()
RETURNS TRIGGER AS $$
DECLARE
    week_num INTEGER;
    payment_date TIMESTAMP WITH TIME ZONE;
    weekly_amount INTEGER;
BEGIN
    -- Only generate payments when status changes to 'active'
    IF NEW.status = 'active' AND OLD.status != 'active' THEN
        weekly_amount := (NEW.total_amount * 0.07)::INTEGER;
        
        -- Generate 26 weekly payments
        FOR week_num IN 1..26 LOOP
            payment_date := (SELECT investment_start_date FROM public.tiers WHERE id = NEW.tier_id) + (week_num * INTERVAL '1 week');
            
            INSERT INTO public.weekly_payments (investment_id, week_number, amount, due_date)
            VALUES (NEW.id, week_num, weekly_amount, payment_date);
        END LOOP;
    END IF;
    
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger to generate weekly payments
CREATE TRIGGER generate_weekly_payments_trigger
    AFTER UPDATE ON public.investments
    FOR EACH ROW
    EXECUTE FUNCTION generate_weekly_payments();

-- Function to update available slots when investment is created
CREATE OR REPLACE FUNCTION update_available_slots()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE public.tiers 
        SET available_slots = available_slots - NEW.number_of_slots
        WHERE id = NEW.tier_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE public.tiers 
        SET available_slots = available_slots + OLD.number_of_slots
        WHERE id = OLD.tier_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ language 'plpgsql';

-- Trigger to update available slots
CREATE TRIGGER update_available_slots_trigger
    AFTER INSERT OR DELETE ON public.investments
    FOR EACH ROW
    EXECUTE FUNCTION update_available_slots();