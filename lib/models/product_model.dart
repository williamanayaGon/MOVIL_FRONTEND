// --- lib/models/product_model.dart ---

class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final int? userId; // <-- AÑADIDO
  final bool isPublished; // <-- AÑADIDO
  // final String? imageUrl; // Descomenta si tienes imágenes

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.userId,
    required this.isPublished,
    // this.imageUrl,
  });

  // Factory constructor: crea un Product desde un JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description:
          json['description'] ?? '', // Maneja si la descripción es nula
      // ¡IMPORTANTE! El driver de Node-Postgres devuelve decimales como Strings.
      // Debemos convertirlos a double en Flutter.
      price: double.parse(json['price'].toString()),

      stock: json['stock'],
      // imageUrl: json['image_url'],
      userId: json['user_id'],
      isPublished: json['is_published'] ?? false,
    );
  }
}
