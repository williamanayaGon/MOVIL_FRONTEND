// --- lib/models/offer_model.dart ---

class Offer {
  final int offerId;
  final double offerPrice;
  final String status;
  final String productName;
  final String buyerEmail;

  Offer({
    required this.offerId,
    required this.offerPrice,
    required this.status,
    required this.productName,
    required this.buyerEmail,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      offerId: json['offer_id'],
      offerPrice: double.parse(json['offer_price'].toString()),
      status: json['status'],
      productName: json['product_name'],
      buyerEmail: json['buyer_email'],
    );
  }
}
