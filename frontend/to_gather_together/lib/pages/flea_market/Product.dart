class Product {
  String title;
  String description;
  int price;
  String imageUrl;

  Product({
    required this.title,
    required this.description,
    required this.price,
    this.imageUrl = '',
  });
}
