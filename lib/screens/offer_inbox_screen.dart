// --- lib/screens/offer_inbox_screen.dart ---

import 'package:flutter/material.dart';
import '../models/offer_model.dart';
import '../services/api_service.dart';

class OfferInboxScreen extends StatefulWidget {
  @override
  _OfferInboxScreenState createState() => _OfferInboxScreenState();
}

class _OfferInboxScreenState extends State<OfferInboxScreen> {
  final ApiService apiService = ApiService();
  late Future<List<Offer>> _offersFuture;

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  void _loadOffers() {
    setState(() {
      _offersFuture = apiService.getReceivedOffers();
    });
  }

  void _handleOffer(int offerId, bool isAccepting) async {
    try {
      if (isAccepting) {
        await apiService.acceptOffer(offerId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Oferta Aceptada'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        await apiService.rejectOffer(offerId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Oferta Rechazada'),
            backgroundColor: Colors.grey,
          ),
        );
      }
      _loadOffers(); // Recarga la lista después de la acción
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bandeja de Ofertas')),
      body: FutureBuilder<List<Offer>>(
        future: _offersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No tienes ofertas pendientes.'));
          }

          final offers = snapshot.data!;
          return ListView.builder(
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Oferta por: ${offer.productName}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text('De: ${offer.buyerEmail}'),
                      Text(
                        'Precio Ofrecido: \$${offer.offerPrice.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.green[700]),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _handleOffer(offer.offerId, false),
                            child: Text(
                              'Rechazar',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _handleOffer(offer.offerId, true),
                            child: Text('Aceptar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
