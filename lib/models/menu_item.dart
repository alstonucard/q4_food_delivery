class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final int colorSeed;
  final String emoji;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.colorSeed,
    required this.emoji,
  });
}
