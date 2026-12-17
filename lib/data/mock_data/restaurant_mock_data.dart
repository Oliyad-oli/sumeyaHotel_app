import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';

class RestaurantMockData {
  RestaurantMockData._();

  static const List<MenuItem> menu = [
    MenuItem(
      id: 'menu-1',
      name: 'Chachapsa & Honey Fatira Breakfast',
      category: 'Breakfast',
      description: 'Warm flaky fatira drizzled with local honey, traditional chachapsa, or fresh organic eggs served from our morning breakfast menu.',
      priceEtb: 420,
      dietary: 'Complimentary with Room Stay',
      imageAsset: AppAssets.menuCard,
    ),
    MenuItem(
      id: 'menu-2',
      name: 'Sumeya Special Beef Tibs',
      category: 'Ethiopian Classics',
      description: 'Sizzling tender beef cubes sautéed with red onions, rosemary, jalapeño, and berbere butter served in our warm dining hall.',
      priceEtb: 850,
      dietary: 'Gluten-Free Injera Available',
      imageAsset: AppAssets.restaurant,
    ),
    MenuItem(
      id: 'menu-3',
      name: 'Sumeya Club & Steak Sandwich',
      category: 'Continental',
      description: 'Freshly toasted double-decker club or seared beef steak & cheese sandwich prepared at our lobby cafe counter.',
      priceEtb: 490,
      dietary: 'Cafe Counter Classic',
      imageAsset: AppAssets.cafeLounge,
    ),
    MenuItem(
      id: 'menu-4',
      name: 'Grilled Nile Perch & Herb Rice',
      category: 'Continental',
      description: 'Lemon-garlic seared fillet served with saffron pilaf, steamed seasonal vegetables, and butter sauce.',
      priceEtb: 960,
      imageAsset: AppAssets.restaurant,
    ),
    MenuItem(
      id: 'menu-5',
      name: 'Harari Macchiato & Ethiopian Coffee',
      category: 'Beverages & Coffee',
      description: 'Single-origin Ethiopian roast espresso layered with steamed milk and served tableside on crystal ware.',
      priceEtb: 180,
      dietary: 'Signature',
      imageAsset: AppAssets.coffeeCup,
    ),
  ];
}
