Sumeya Hotel

Welcome to Sumeya Hotel, your premier destination for warm Ethiopian hospitality, comfortable accommodations, and memorable dining experiences in Harar, Ethiopia.

About the Sumeya Hotel App

This is the official mobile application for Sumeya Hotel, designed to bring convenience, comfort, and personalized service right to our guests' fingertips. Whether you are planning your stay or already visiting us, the app makes every part of your experience effortless.

What You Can Do

• Explore Rooms & Suites: View detailed descriptions, amenities, and photos of our accommodations before you book.
• Instant Room Reservations: Check room availability and reserve your stay in just a few taps.
• Restaurant & Dining: Browse our dining menu, discover local and international dishes, and order directly for room service or table dining.
• Hotel Services & Amenities: Request housekeeping, laundry, airport transfers, and other guest services anytime during your stay.
• Stay Connected: Receive booking confirmations, special offers, and quick assistance from our 24-hour front desk.

Experience Sumeya Hotel

At Sumeya Hotel, we combine modern comfort with authentic hospitality to ensure every guest feels right at home.

---

## Development (Flutter + Supabase)

This app is built with Flutter and Supabase (Auth + Postgres + RLS/RPC).

### Run
```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=config/supabase.json
```

### Notes
- Use only the Supabase **anon/publishable** key in the app. Never use service-role keys in Flutter/Git.
- Supabase SQL migrations, seed, and tests are in `supabase/`.
- See `docs/APP_UPDATES.md` for recent implementation and integration notes.
