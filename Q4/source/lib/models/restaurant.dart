import 'menu_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final int reviewCount;
  final int deliveryTime; // in minutes
  final double deliveryFee;
  final int colorSeed;
  final String emoji;
  final bool isOpen;
  final List<MenuItem> menu;
  final List<String> categories;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.colorSeed,
    required this.emoji,
    required this.isOpen,
    required this.menu,
    required this.categories,
  });
}
