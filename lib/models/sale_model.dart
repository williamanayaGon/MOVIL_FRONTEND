// --- lib/models/sale_model.dart ---

class Sale {
  final int saleId;
  final DateTime saleDate;
  final double totalAmount;
  final String userEmail;
  final List<SaleItem> items;

  Sale({
    required this.saleId,
    required this.saleDate,
    required this.totalAmount,
    required this.userEmail,
    required this.items,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    // Si 'items' es nulo (ningún producto), usa una lista vacía
    var itemsList = json['items'] as List? ?? [];
    List<SaleItem> items = itemsList.map((i) => SaleItem.fromJson(i)).toList();

    return Sale(
      saleId: json['sale_id'],
      saleDate: DateTime.parse(json['sale_date']),
      totalAmount: double.parse(json['total_amount'].toString()),
      userEmail: json['user_email'],
      items: items,
    );
  }
}

class SaleItem {
  final String productName;
  final int quantity;
  final double priceAtSale;

  SaleItem({
    required this.productName,
    required this.quantity,
    required this.priceAtSale,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      productName: json['product_name'],
      quantity: json['quantity'],
      priceAtSale: double.parse(json['price_at_sale'].toString()),
    );
  }
}
