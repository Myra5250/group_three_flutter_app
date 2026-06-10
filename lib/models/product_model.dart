class Product {
  final int id;
  final String name;
  final String formattedPrice;
  final String? image;
  final String? description;
  final String? category;
  final String? brandName;
  final double? rating;
  final int? reviewCount;
  final bool inStock;
  final int stockQuantity;
  final bool isNewArrival;
  final bool isTrending;
  final bool isFeatured;
  final bool onSale;

  Product({
    required this.id,
    required this.name,
    required this.formattedPrice,
    this.image,
    this.description,
    this.category,
    this.brandName,
    this.rating,
    this.reviewCount,
    this.inStock = true,
    this.stockQuantity = 0,
    this.isNewArrival = false,
    this.isTrending = false,
    this.isFeatured = false,
    this.onSale = false,
  });

  bool get isLowStock => inStock && stockQuantity > 0 && stockQuantity <= 10;

  factory Product.fromJson(Map<String, dynamic> json) {
    final stockQty = json['stock_quantity'] ?? json['stock'] ?? 0;
    final qty = stockQty is int ? stockQty : int.tryParse('$stockQty') ?? 0;

    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      formattedPrice: json['formatted_price'] ?? '',
      image: json['main_image'] ?? json['image'],
      description: json['short_description'] ?? json['description'],
      category: json['category']?['name'],
      brandName: json['brand']?['name'],
      rating: double.tryParse(
        (json['average_rating'] ?? json['rating'])?.toString() ?? '',
      ),
      reviewCount: json['review_count'] ?? json['reviews_count'],
      inStock: json['in_stock'] ?? qty > 0,
      stockQuantity: qty,
      isNewArrival: json['is_new_arrival'] == true,
      isTrending: json['is_trending'] == true,
      isFeatured: json['is_featured'] == true,
      onSale: json['on_sale'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'formatted_price': formattedPrice,
      'main_image': image,
      'short_description': description,
    };
  }
}
