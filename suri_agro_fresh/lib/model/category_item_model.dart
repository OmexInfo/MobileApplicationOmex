class CategoryItem {
  final int id;
  final String name;
  final String image;
  final int qty;

  CategoryItem({required this.id, required this.name, required this.image, required this.qty});

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(id: json['itemTypeId'] ?? 0, name: json['itemTypeName'] ?? '', image: json['itemTypeImage'] ?? '', qty: json["itemTypeQty"] ?? 0);
  }
}
