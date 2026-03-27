-- security_hardening.sql
-- Run this in your Supabase SQL Editor to enforce RLS and prevent role escalation.

-- 1. Ensure RLS is enabled
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arenas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arena_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- 2. Clean up existing policies for idempotent run
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Admins can view all profiles" ON public.profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Arenas are publicly viewable" ON public.arenas;
DROP POLICY IF EXISTS "Admins can manage arenas" ON public.arenas;
DROP POLICY IF EXISTS "Arena slots are publicly viewable" ON public.arena_slots;
DROP POLICY IF EXISTS "Admins can manage arena slots" ON public.arena_slots;
DROP POLICY IF EXISTS "Users can view their own bookings" ON public.bookings;
DROP POLICY IF EXISTS "Admins can view all bookings" ON public.bookings;
DROP POLICY IF EXISTS "Users can create their own bookings" ON public.bookings;

-- 3. Profiles Policies
CREATE POLICY "Users can view their own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Admins can view all profiles" ON public.profiles
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Users can update their own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- 4. Arenas & Slots Policies (Public Read, Admin Write)
CREATE POLICY "Arenas are publicly viewable" ON public.arenas
  FOR SELECT USING (true);

CREATE POLICY "Admins can manage arenas" ON public.arenas
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Arena slots are publicly viewable" ON public.arena_slots
  FOR SELECT USING (true);

CREATE POLICY "Admins can manage arena slots" ON public.arena_slots
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

-- 5. Bookings Policies (Owner Read/Create, Admin Read/Update)
CREATE POLICY "Users can view their own bookings" ON public.bookings
  FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Admins can view all bookings" ON public.bookings
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Users can create their own bookings" ON public.bookings
  FOR INSERT WITH CHECK (user_id = auth.uid());

-- 6. Role Protection Trigger
-- This prevents a user from updating their own 'role' or 'loyalty_points' via the API
CREATE OR REPLACE FUNCTION public.protect_sensitive_fields()
RETURNS TRIGGER AS $$
BEGIN
  IF (TG_OP = 'UPDATE') THEN
    IF (NEW.role != OLD.role) OR (NEW.loyalty_points != OLD.loyalty_points) THEN
      -- Only allow the update if the user IS an admin (admins can manage other admins' roles if needed, though usually restricted)
      IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin') THEN
        RAISE EXCEPTION 'Unauthorized column update: role or loyalty_points';
      END IF;
    END IF;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS tr_protect_sensitive_fields ON public.profiles;
CREATE TRIGGER tr_protect_sensitive_fields
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.protect_sensitive_fields();
