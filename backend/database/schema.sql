-- Force Playing Field: Enterprise Database Schema

-- 1. Enable PostGIS for Geo-spatial support
CREATE EXTENSION IF NOT EXISTS postgis;

-- 2. User Roles Enum (Idempotent)
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
        CREATE TYPE public.user_role AS ENUM ('user', 'admin');
    END IF;
END $$;

-- 3. Profiles Table (Extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  full_name TEXT,
  phone_number TEXT UNIQUE,
  avatar_url TEXT,
  role public.user_role DEFAULT 'user',
  loyalty_points INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Automatically create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, phone_number, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email),
    NEW.raw_user_meta_data->>'phone_number',
    'user' -- Hardcoded role to prevent escalation via metadata
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Idempotent Trigger Creation
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'on_auth_user_created') THEN
        CREATE TRIGGER on_auth_user_created
          AFTER INSERT ON auth.users
          FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
    END IF;
END $$;

-- 3. Arenas (Venues)
CREATE TABLE IF NOT EXISTS public.arenas (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  address TEXT NOT NULL,
  location GEOGRAPHY(POINT) NOT NULL,
  images TEXT[] DEFAULT '{}',
  amenities TEXT[] DEFAULT '{}',
  is_active BOOLEAN DEFAULT TRUE,
  owner_id UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Arena Slots
CREATE TABLE IF NOT EXISTS public.arena_slots (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  arena_id UUID REFERENCES public.arenas(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  is_available BOOLEAN DEFAULT TRUE,
  CONSTRAINT unique_slot UNIQUE (arena_id, start_time, end_time)
);

-- 5. Bookings
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'booking_status') THEN
        CREATE TYPE booking_status AS ENUM ('pending', 'confirmed', 'cancelled', 'completed');
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS public.bookings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id),
  slot_id UUID REFERENCES public.arena_slots(id),
  total_price DECIMAL(10, 2) NOT NULL,
  status booking_status DEFAULT 'pending',
  payment_id TEXT, -- Reference to Payment Gateway
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Indices for Performance (Robust Idempotency)
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_arenas_location') THEN
        CREATE INDEX idx_arenas_location ON public.arenas USING GIST (location);
    END IF;
END $$;

DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_slots_time') THEN
        CREATE INDEX idx_slots_time ON public.arena_slots (start_time, end_time);
    END IF;
END $$;

DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_bookings_user') THEN
        CREATE INDEX idx_bookings_user ON public.bookings (user_id);
    END IF;
END $$;

-- 7. Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arenas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arena_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- 8. Admin User Setup (Optional: Use Supabase Dashboard or script)
-- To create the admin user via SQL (requires pgcrypto for password hashing if not using Supabase Auth API):
-- INSERT INTO auth.users (id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, confirmation_token, recovery_token)
-- VALUES (
--   gen_random_uuid(),
--   'admin@fpf.com',
--   crypt('Admin@123', gen_salt('bf')),
--   now(),
--   '{"provider":"email","providers":["email"]}',
--   '{"full_name":"FPF Admin","role":"admin"}',
--   now(),
--   now(),
--   'authenticated',
--   '',
--   ''
-- );
