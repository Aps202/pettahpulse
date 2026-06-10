class Shop {
  final String id;
  final String name;
  final String ownerId;
  final String category;
  final String description;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;
  final List<String> items;
  final double minPrice;
  final double maxPrice;
  final double rating;
  final int reviewCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  Shop({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.category,
    required this.description,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.items,
    required this.minPrice,
    required this.maxPrice,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });
}
