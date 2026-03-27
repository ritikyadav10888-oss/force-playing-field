-- fix_admin_role.sql
-- Run this in your Supabase SQL Editor to correctly set the admin role for admin@fpf.com

-- 1. Update public.profiles table
UPDATE public.profiles 
SET role = 'admin' 
WHERE id IN (SELECT id FROM auth.users WHERE email = 'admin@fpf.com');

-- 2. Update auth.users metadata (for Flutter's app_router)
UPDATE auth.users 
SET raw_user_meta_data = 
  CASE 
    WHEN raw_user_meta_data IS NULL THEN '{"role": "admin"}'::jsonb
    ELSE raw_user_meta_data || '{"role": "admin"}'::jsonb
  END
WHERE email = 'admin@fpf.com';
