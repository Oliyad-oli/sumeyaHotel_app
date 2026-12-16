import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/promotional_offer.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';

/// Local prototype data sourced directly from the Sumeya Hotel website.
class HomeMockData {
  HomeMockData._();

  static const HotelInfo hotelInfo = HotelInfo(
    name: 'Sumeya Hotel',
    locationBanner: 'Charleville Avenue · Harar, Ethiopia',
    heroTitle: 'Welcome to Sumeya Hotel',
    heroSubtitle:
        'Warm hospitality and timeless comfort in the heart of Harar.',
    aboutEyebrow: 'Silase Landmark · Charleville Avenue',
    aboutHeading: 'Timeless Ethiopian Hospitality in the Heart of Harar',
    aboutSummary:
        'Recognized across Silase by our signature crimson-and-gold facade, tranquil gated courtyard, and sunlit private balconies, Sumeya Hotel welcomes every guest with genuine warmth and quiet elegance.',
    aboutHighlights: [
      'Distinctive red-and-yellow multi-story facade',
      'Private guest balconies overlooking Silase',
      'Gated entrance & free front parking courtyard',
      '100% smoke-free indoor environment',
    ],
    address: 'Charleville Avenue, Silase Area, Harar, Harari Region, Ethiopia',
    receptionPhone: '+251 91 103 8120',
    toursPhone: '+251 93 340 4668',
    email: 'reservations@sumeyahotel.et',
    checkInTime: '2:00 PM',
    checkOutTime: '11:00 AM',
    smokeFreePolicy: '100% Smoke-Free Property',
  );

  static const List<RoomCategory> featuredRooms = [
    RoomCategory(
      id: 'standard-single',
      name: 'Standard Single Room',
      tagline:
          'Quiet courtyard retreat for solo travelers and visiting professionals',
      description:
          'Designed for comfort after exploring Harar or attending business in the Silase commercial district. Features crisp cotton bedding, writing desk, smart TV, and high-speed Wi-Fi.',
      baseRateEtb: 3200,
      maxGuests: 1,
      sizeSqm: 22,
      bedConfig: '1 Queen Bed',
      balconyIncluded: false,
      amenities: [
        'Private Bathroom',
        'Complimentary Breakfast',
        'High-Speed Wi-Fi',
        'Writing Desk',
      ],
      imageAsset: AppAssets.singleRoomDesk,
      availableUnits: 2,
    ),
    RoomCategory(
      id: 'double-twin',
      name: 'Double / Twin Room',
      tagline:
          'Spacious twin or double accommodation with cozy lounge seating',
      description:
          'Ideal for companions, families, and cultural tour guests visiting Harar Jugol. Generous floor space, window table seating, private bathroom, and select rooms with balconies.',
      baseRateEtb: 4500,
      maxGuests: 2,
      sizeSqm: 30,
      bedConfig: '2 Twin or 1 Double Bed',
      balconyIncluded: true,
      amenities: [
        'Private Balcony',
        'Complimentary Breakfast',
        'High-Speed Wi-Fi',
        'Window Lounge',
      ],
      imageAsset: AppAssets.doubleBeds,
      availableUnits: 1,
    ),
    RoomCategory(
      id: 'king-executive',
      name: 'King / Executive Suite',
      tagline:
          'Top-floor panoramic suite with executive desk and sitting lounge',
      description:
          'Our flagship guest sanctuary featuring a plush king-size bed, ergonomic executive workspace, sunlit seating alcove, enclosed multi-jet shower, and Silase balcony views.',
      baseRateEtb: 6800,
      maxGuests: 3,
      sizeSqm: 44,
      bedConfig: '1 King Bed + Lounge',
      balconyIncluded: true,
      amenities: [
        'Private Guest Balcony',
        'Multi-Jet Shower',
        'Executive Desk',
        'Complimentary Breakfast',
      ],
      imageAsset: AppAssets.kingBed,
      availableUnits: 2,
    ),
  ];

  static const List<HotelService> popularServices = [
    HotelService(
      id: 'srv-restaurant',
      name: 'On-Site Restaurant & Dining Hall',
      category: 'Dining',
      description:
          'Warm seated dining hall serving traditional Harari and Ethiopian dishes, freshly made sandwiches, and evening dinner service.',
      schedule: 'Daily Meal Service · Check Desk for Hours',
      priceEtb: 0,
      complimentary: false,
      featured: true,
      imageAsset: AppAssets.restaurant,
    ),
    HotelService(
      id: 'srv-cafe',
      name: 'Espresso Coffee Bar & Lounge',
      category: 'Leisure',
      description:
          'Relaxing lobby espresso counter and cushioned armchair lounge with freshly brewed Ethiopian coffee, pastries, and dual TVs.',
      schedule: 'Daily · Morning to Evening',
      priceEtb: 0,
      complimentary: false,
      featured: true,
      imageAsset: AppAssets.cafeLounge,
    ),
    HotelService(
      id: 'srv-wifi',
      name: 'Free High-Speed Wi-Fi',
      category: 'Connectivity',
      description:
          'Dedicated wireless access routers across all guest floors for seamless remote work, video calls, and travel planning.',
      schedule: '24/7 Complimentary',
      priceEtb: 0,
      complimentary: true,
      featured: true,
      imageAsset: AppAssets.coffeeCup,
    ),
    HotelService(
      id: 'srv-majlis',
      name: 'Traditional Harari Majlis Lounge',
      category: 'Business',
      description:
          'Spacious cushioned Ethiopian-style social and delegation lounge ideal for family gatherings, cultural meetings, and briefings.',
      schedule: 'By Reservation at Reception',
      priceEtb: 2500,
      complimentary: false,
      featured: true,
      imageAsset: AppAssets.majlisLounge,
    ),
    HotelService(
      id: 'srv-parking',
      name: 'Free Gated Courtyard Parking',
      category: 'Transport',
      description:
          'Secure stone-paved front courtyard parking behind our gated Charleville Avenue entrance for sedans and tour SUVs.',
      schedule: '24/7 Complimentary for Guests',
      priceEtb: 0,
      complimentary: true,
      featured: true,
      imageAsset: AppAssets.exterior,
    ),
  ];

  static List<PromotionalOffer> specialOffers() {
    final now = DateTime.now();
    return [
      PromotionalOffer(
        id: 'offer-harar10',
        title: 'Harar Heritage Escape',
        code: 'HARAR10',
        discountPercent: 10,
        validUntil: now.add(const Duration(days: 90)),
        categoryTag: 'Weekend & Cultural Stays',
        description:
            'Save 10% on stays of 2+ nights plus priority concierge booking for Jugol Old City & Hyena Gate tours.',
      ),
      PromotionalOffer(
        id: 'offer-exec15',
        title: 'Executive Business Package',
        code: 'EXEC15',
        discountPercent: 15,
        validUntil: now.add(const Duration(days: 120)),
        categoryTag: 'Corporate & Diplomatic',
        description:
            '15% savings on King Executive Suites including complimentary meeting lounge access and late 1:00 PM check-out.',
      ),
      PromotionalOffer(
        id: 'offer-sumeya20',
        title: 'Extended Stay Retreat',
        code: 'SUMEYA20',
        discountPercent: 20,
        validUntil: now.add(const Duration(days: 60)),
        categoryTag: '5+ Nights Long Stay',
        description:
            'Enjoy 20% off room rates for guests staying five nights or longer, with complimentary laundry pressing.',
      ),
    ];
  }

  static const List<MenuItem> restaurantPreviewItems = [
    MenuItem(
      id: 'menu-1',
      name: 'Chachapsa & Honey Fatira',
      category: 'Breakfast',
      description:
          'Warm flaky fatira drizzled with local honey, traditional chachapsa, or fresh organic eggs from our morning menu.',
      priceEtb: 420,
      dietary: 'Complimentary with Stay',
      imageAsset: AppAssets.cafeLounge,
    ),
    MenuItem(
      id: 'menu-2',
      name: 'Sumeya Special Beef Tibs',
      category: 'Ethiopian Classics',
      description:
          'Sizzling tender beef cubes sautéed with red onions, rosemary, jalapeño, and spiced butter in our dining hall.',
      priceEtb: 850,
      dietary: 'Fresh Injera Included',
      imageAsset: AppAssets.restaurant,
    ),
    MenuItem(
      id: 'menu-5',
      name: 'Harari Macchiato & Coffee',
      category: 'Espresso Bar',
      description:
          'Single-origin Ethiopian roast espresso layered with steamed milk and served tableside in our lobby lounge.',
      priceEtb: 180,
      dietary: 'Signature Roast',
      imageAsset: AppAssets.coffeeCup,
    ),
  ];
}
