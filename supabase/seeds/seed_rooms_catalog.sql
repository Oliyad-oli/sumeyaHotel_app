-- Sumeya Hotel - Room catalog seed (DEV/STAGING)
-- Purpose: populate public.room_categories and public.rooms with real UUID rows
-- so the Flutter app can pass valid UUID category IDs to create_booking_secure.
--
-- Why this is needed:
-- The Flutter app falls back to local mock categories (slug IDs like "standard-single")
-- when Supabase room_categories/rooms are empty. create_booking_secure expects a UUID
-- category_id, so booking will be blocked until real rows exist.
--
-- Safe to re-run: uses natural-key upserts (slug / room_number).
-- Review before running on any environment. Run in Supabase SQL Editor (dev/staging).

begin;

-- Categories
insert into public.room_categories (
  id, slug, name, description, base_rate_etb, max_occupancy, amenities, is_active
) values
  (
    '11111111-1111-4111-8111-111111111111',
    'standard-single',
    'Standard Single Room',
    'Designed for comfort after exploring Harar or attending business in the Silase commercial district. Features crisp cotton bedding, a writing desk, private bathroom, and high-speed Wi-Fi.',
    3200,
    1,
    array['Wi-Fi', 'Private Bathroom', 'Desk', 'TV', 'Wardrobe'],
    true
  ),
  (
    '22222222-2222-4222-8222-222222222222',
    'double-twin',
    'Double / Twin Room',
    'Spacious room for two guests with flexible bedding, private bathroom, and comfortable seating area.',
    4500,
    2,
    array['Wi-Fi', 'Private Bathroom', 'TV', 'Wardrobe', 'Seating Area'],
    true
  ),
  (
    '33333333-3333-4333-8333-333333333333',
    'king-executive',
    'King / Executive Suite',
    'Premium suite with king bed, extra space, and elevated comfort for families or executive stays.',
    6800,
    3,
    array['Wi-Fi', 'Private Bathroom', 'TV', 'Wardrobe', 'Balcony', 'Lounge Area'],
    true
  )
on conflict (slug) do update set
  name = excluded.name,
  description = excluded.description,
  base_rate_etb = excluded.base_rate_etb,
  max_occupancy = excluded.max_occupancy,
  amenities = excluded.amenities,
  is_active = excluded.is_active;

-- Rooms (use the actual category IDs currently in DB by slug)
insert into public.rooms (
  id, category_id, room_number, floor, status, is_active
)
select v.id, c.id, v.room_number, v.floor, v.status::public.room_status, v.is_active
from (
  values
    ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1'::uuid, 'standard-single', '101', 1, 'available', true),
    ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2'::uuid, 'standard-single', '102', 1, 'available', true),
    ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3'::uuid, 'standard-single', '103', 1, 'available', true),
    ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4'::uuid, 'standard-single', '104', 1, 'available', true),
    ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'::uuid, 'double-twin',    '201', 2, 'available', true),
    ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb2'::uuid, 'double-twin',    '202', 2, 'available', true),
    ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb3'::uuid, 'double-twin',    '203', 2, 'available', true),
    ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb4'::uuid, 'double-twin',    '204', 2, 'available', true),
    ('cccccccc-cccc-4ccc-8ccc-ccccccccccc1'::uuid, 'king-executive', '301', 3, 'available', true),
    ('cccccccc-cccc-4ccc-8ccc-ccccccccccc2'::uuid, 'king-executive', '302', 3, 'available', true),
    ('cccccccc-cccc-4ccc-8ccc-ccccccccccc3'::uuid, 'king-executive', '303', 3, 'available', true),
    ('cccccccc-cccc-4ccc-8ccc-ccccccccccc4'::uuid, 'king-executive', '304', 3, 'available', true)
) as v(id, slug, room_number, floor, status, is_active)
join public.room_categories c on c.slug = v.slug
on conflict (room_number) do update set
  category_id = excluded.category_id,
  floor = excluded.floor,
  status = excluded.status,
  is_active = excluded.is_active;

commit;

-- Verify (should show UUID ids, not slugs)
select id, slug, name, base_rate_etb, max_occupancy, is_active
from public.room_categories
order by base_rate_etb;

select r.id, c.slug as category_slug, r.room_number, r.floor, r.status, r.is_active
from public.rooms r
join public.room_categories c on c.id = r.category_id
order by r.room_number;
