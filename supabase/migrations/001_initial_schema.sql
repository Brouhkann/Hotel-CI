-- HotelCI Database Schema
-- Run this in your Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    phone TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('user', 'hotelier')),
    city TEXT,
    avatar_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- HOTELS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS hotels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    owner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    address TEXT NOT NULL,
    description TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    phone TEXT,
    whatsapp TEXT,
    amenities TEXT[] DEFAULT '{}',
    photos TEXT[] DEFAULT '{}',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_hotels_city ON hotels(city);
CREATE INDEX idx_hotels_owner ON hotels(owner_id);

-- ============================================
-- ROOMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS rooms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    type TEXT NOT NULL,
    name TEXT NOT NULL,
    price INTEGER NOT NULL,
    capacity INTEGER NOT NULL DEFAULT 2,
    description TEXT,
    photos TEXT[] DEFAULT '{}',
    is_available BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_rooms_hotel ON rooms(hotel_id);

-- ============================================
-- BOOSTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS boosts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    total_amount INTEGER NOT NULL,
    remaining_amount INTEGER NOT NULL,
    duration_days INTEGER NOT NULL,
    remaining_days INTEGER NOT NULL,
    daily_budget DOUBLE PRECISION NOT NULL,
    start_date TIMESTAMPTZ NOT NULL,
    end_date TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_boosts_hotel ON boosts(hotel_id);
CREATE INDEX idx_boosts_active ON boosts(is_active) WHERE is_active = TRUE;

-- ============================================
-- PROMOTIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS promotions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    room_id UUID REFERENCES rooms(id) ON DELETE SET NULL,
    original_price INTEGER NOT NULL,
    promo_price INTEGER NOT NULL,
    discount_percent INTEGER NOT NULL,
    commission_amount INTEGER NOT NULL DEFAULT 0,
    starts_at TIMESTAMPTZ NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_promotions_hotel ON promotions(hotel_id);
CREATE INDEX idx_promotions_active ON promotions(is_active, expires_at) WHERE is_active = TRUE;

-- ============================================
-- PAYMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    hotel_id UUID REFERENCES hotels(id) ON DELETE SET NULL,
    type TEXT NOT NULL,
    amount INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    reference TEXT,
    payment_method TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_payments_user ON payments(user_id);

-- ============================================
-- HOTEL VIEWS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS hotel_views (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    viewed_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_hotel_views_hotel ON hotel_views(hotel_id);

-- ============================================
-- HOTEL CLICKS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS hotel_clicks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    click_type TEXT NOT NULL,
    clicked_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_hotel_clicks_hotel ON hotel_clicks(hotel_id);

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Users
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own profile"
    ON users FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON users FOR UPDATE
    USING (auth.uid() = id);

CREATE POLICY "Anyone can insert during registration"
    ON users FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Hotels
ALTER TABLE hotels ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Hotels are publicly readable"
    ON hotels FOR SELECT
    USING (TRUE);

CREATE POLICY "Hoteliers can insert hotels"
    ON hotels FOR INSERT
    WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "Hoteliers can update own hotels"
    ON hotels FOR UPDATE
    USING (auth.uid() = owner_id);

CREATE POLICY "Hoteliers can delete own hotels"
    ON hotels FOR DELETE
    USING (auth.uid() = owner_id);

-- Rooms
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Rooms are publicly readable"
    ON rooms FOR SELECT
    USING (TRUE);

CREATE POLICY "Hoteliers can manage rooms"
    ON rooms FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = rooms.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

CREATE POLICY "Hoteliers can update own rooms"
    ON rooms FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = rooms.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

CREATE POLICY "Hoteliers can delete own rooms"
    ON rooms FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = rooms.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

-- Boosts
ALTER TABLE boosts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Boosts are publicly readable"
    ON boosts FOR SELECT
    USING (TRUE);

CREATE POLICY "Hoteliers can manage boosts"
    ON boosts FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = boosts.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

CREATE POLICY "Hoteliers can update own boosts"
    ON boosts FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = boosts.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

-- Promotions
ALTER TABLE promotions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Promotions are publicly readable"
    ON promotions FOR SELECT
    USING (TRUE);

CREATE POLICY "Hoteliers can manage promotions"
    ON promotions FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = promotions.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

-- Payments
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own payments"
    ON payments FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert payments"
    ON payments FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Hotel views
ALTER TABLE hotel_views ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can insert views"
    ON hotel_views FOR INSERT
    WITH CHECK (TRUE);

CREATE POLICY "Hotel owners can read views"
    ON hotel_views FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = hotel_views.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

-- Hotel clicks
ALTER TABLE hotel_clicks ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can insert clicks"
    ON hotel_clicks FOR INSERT
    WITH CHECK (TRUE);

CREATE POLICY "Hotel owners can read clicks"
    ON hotel_clicks FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM hotels WHERE hotels.id = hotel_clicks.hotel_id AND hotels.owner_id = auth.uid()
        )
    );

-- ============================================
-- FUNCTION: Daily boost recalculation (for cron)
-- ============================================
CREATE OR REPLACE FUNCTION recalculate_boosts()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    -- Deactivate expired boosts
    UPDATE boosts
    SET is_active = FALSE
    WHERE is_active = TRUE AND (end_date < NOW() OR remaining_days <= 0 OR remaining_amount <= 0);

    -- Decrement remaining days and amount for active boosts
    UPDATE boosts
    SET
        remaining_days = remaining_days - 1,
        remaining_amount = remaining_amount - daily_budget::integer,
        daily_budget = CASE
            WHEN remaining_days - 1 > 0
            THEN (remaining_amount - daily_budget::integer)::double precision / (remaining_days - 1)
            ELSE 0
        END
    WHERE is_active = TRUE AND remaining_days > 0;
END;
$$;
