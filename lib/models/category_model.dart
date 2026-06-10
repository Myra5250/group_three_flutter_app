class CategoryModel {
  final int id;
  final String name;
  final String imageUrl;
  final String? bannerUrl;
  final String? description;

  CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.bannerUrl,
    this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imageUrl: json['full_image_url'] ?? json['image'] ?? '',
      bannerUrl: json['full_banner_url'] ?? json['banner'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'bannerUrl': bannerUrl,
      'description': description,
    };
  }
}
