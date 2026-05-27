class Product {
  final String id;
  final String name;
  final double price;
  final String category;
  final String imageUrl;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    print('Product.fromJson raw: $json'); // Debug print
    
    return Product(
      id: json['_id']?.toString() ?? '',  // Ensure string
      name: json['name']?.toString() ?? '', // Convert to string
      price: (json['price'] is int) 
          ? (json['price'] as int).toDouble() 
          : (json['price'] as double?) ?? 0.0, // Handle both int and double
      category: json['category']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? 'https://via.placeholder.com/300x200?text=No+Image',
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString()) 
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'].toString()) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
    };
  }
}