
// Yeh model Chef ke menu mein har meal ka data rakhta hai.
class MenuItemModel {
  final String id;
  final String chefId;
  final String name;
  final String description;
  final String ingredients;
  final String prepTime;

  // Full portion ki existing price field
  final double price;

  // Portion-wise prices
  final double halfPrice;
  final double fullPrice;
  final double familyPrice;

  final String imageUrl;
  final bool isAvailable;
  final String? updatedAt;
  final String chefName;
  final String category;

  MenuItemModel({
    required this.id,
    required this.chefId,
    required this.name,
    required this.description,
    this.ingredients = '',
    this.prepTime = '',
    required this.price,
    this.halfPrice = 0,
    double? fullPrice,
    this.familyPrice = 0,
    this.imageUrl = '',
    this.isAvailable = true,
    this.updatedAt,
    this.chefName = '',
    this.category = 'Desi',
  }) : fullPrice = fullPrice ?? price;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chefId': chefId,
      'name': name,
      'description': description,
      'ingredients': ingredients,
      'prepTime': prepTime,
      'price': price,
      'halfPrice': halfPrice,
      'fullPrice': fullPrice,
      'familyPrice': familyPrice,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable ? 1 : 0,
      'updatedAt': updatedAt,
      'chefName': chefName,
      'category': category,
    };
  }

  factory MenuItemModel.fromMap(Map<String, dynamic> map) {
    return MenuItemModel(
      id: map['id'] ?? '',
      chefId: map['chefId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      ingredients: (map['ingredients'] ?? '').toString(),
      prepTime: (map['prepTime'] ?? '').toString(),
      price: (map['price'] ?? map['fullPrice'] ?? 0).toDouble(),
      halfPrice: (map['halfPrice'] ?? 0).toDouble(),
      fullPrice: (map['fullPrice'] ?? map['price'] ?? 0).toDouble(),
      familyPrice: (map['familyPrice'] ?? 0).toDouble(),

      imageUrl: (map['imageUrl'] ?? '').toString().isEmpty
          ? ''
          : (map['imageUrl'].toString().startsWith('assets/') ||
          map['imageUrl'].toString().contains('/') ||
          map['imageUrl'].toString().contains('\\')
          ? map['imageUrl']
          : 'assets/images/${map['imageUrl']}'),


      isAvailable: map['isAvailable'] == null
          ? true
          : (map['isAvailable'] == true || map['isAvailable'] == 1),
      updatedAt: map['updatedAt'],
      chefName: map['chefName'] ?? '',
      category: map['category'] ?? 'Desi',
    );
  }
}
