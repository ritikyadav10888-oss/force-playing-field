-- Seed Actual Arena Data for Mumbai, Thane, and Pune areas

-- 1. Get an Admin User ID (Assuming the seeded admin exists)
-- This is just for reference, in a real script you'd query for the ID or use a fixed UUID
-- SELECT id FROM profiles WHERE role = 'admin' LIMIT 1;

-- 2. Insert Arenas
INSERT INTO public.arenas (name, description, address, location, images, amenities, owner_id)
VALUES 
(
    'Borivali Sports Arena', 
    'Premium multi-sport facility featuring 4 Outdoor Football Pitches, 2 Indoor AC Pitches, and 3 Professional Pickleball Courts.', 
    'SVP Road, Borivali West, Mumbai', 
    ST_SetSRID(ST_MakePoint(72.8541, 19.2288), 4326)::geography,
    '{"https://images.unsplash.com/photo-1551958219-acbc4d75a2a5?w=800", "https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800"}',
    '{"Flood Lights", "Indoor Pitches", "Parking", "Changing Rooms"}',
    NULL -- Replace with actual admin UUID
),
(
    'Dahisar Turf Park', 
    'Specialized 4-turf complex optimized for 5-a-side Football and Box Cricket.', 
    'Link Road, Dahisar East, Mumbai', 
    ST_SetSRID(ST_MakePoint(72.8591, 19.2488), 4326)::geography,
    '{"https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800"}',
    '{"Flood Lights", "Cafeteria"}',
    NULL
),
(
    'Thane Brahmand Club', 
    'Exclusive Badminton facility with 3 Professional BWF-standard wooden courts.', 
    'Brahmand Phase 4, GB Road, Thane', 
    ST_SetSRID(ST_MakePoint(72.9833, 19.2433), 4326)::geography,
    '{"https://images.unsplash.com/photo-1511886929837-554d1f59e80b?w=800"}',
    '{"AC Courts", "Equipment Rental", "Shower"}',
    NULL
),
(
    'Model Colony Arena', 
    'Premium community sports hub with 3 high-performance turfs and 1 pickleball court.', 
    'Model Colony, Shivajinagar, Pune', 
    ST_SetSRID(ST_MakePoint(73.8333, 18.5333), 4326)::geography,
    '{"https://images.unsplash.com/photo-1554068865-24cecd4e34b8?w=800"}',
    '{"Flood Lights", "Parking"}',
    NULL
),
(
    'Matoshree Sports Hub', 
    'Dedicated 2-court Pickleball facility with professional surfacing and lighting.', 
    'Matoshree Club, Jogeshwari-Vikhroli Link Road, Mumbai', 
    ST_SetSRID(ST_MakePoint(72.8733, 19.1333), 4326)::geography,
    '{"https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800"}',
    '{"Flood Lights", "Water Station"}',
    NULL
);

-- Note: In Supabase, you might need to create individual slots for these arenas 
-- to make them bookable in the frontend.
