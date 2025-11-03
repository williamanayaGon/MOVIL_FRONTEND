// --- lib/screens/marketplace_screen.dart ---
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MarketplaceScreen extends StatefulWidget {
  @override
  _MarketplaceScreenState createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final ApiService apiService = ApiService();
  late Future<List<dynamic>> _marketFuture;

  @override
  void initState() {
    super.initState();
    _marketFuture = apiService.getMarketplace();
  }

  // --- (NUEVO) Diálogo para hacer una oferta ---
  void _showOfferDialog(dynamic product) {
    final _offerController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Hacer Oferta por: ${product['name']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Precio base: \$${double.parse(product['price'].toString()).toStringAsFixed(2)}',
              ),
              SizedBox(height: 10),
              TextField(
                controller: _offerController,
                decoration: InputDecoration(
                  labelText: 'Tu oferta (\$)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancelar'),
              onPressed: () => Navigator.pop(ctx),
            ),
            FilledButton(
              child: Text('Enviar Oferta'),
              onPressed: () async {
                final double? offerPrice = double.tryParse(
                  _offerController.text,
                );
                if (offerPrice == null || offerPrice <= 0) {
                  // Muestra error si el precio no es válido
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Por favor, ingresa un precio válido.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  // Llama a la API
                  await apiService.createOffer(
                    product['product_id'],
                    product['seller_id'],
                    offerPrice,
                  );

                  Navigator.pop(ctx); // Cierra el diálogo
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('¡Oferta enviada!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  Navigator.pop(ctx); // Cierra el diálogo
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al enviar oferta: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mercado (Productos de otros)')),
      body: FutureBuilder<List<dynamic>>(
        future: _marketFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No hay productos publicados.'));
          }

          final products = snapshot.data!;
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  title: Text(product['name']),
                  subtitle: Text('Vendido por: ${product['seller_email']}'),
                  trailing: Text(
                    '\$${double.parse(product['price'].toString()).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  onTap: () {
                    // ¡Ahora abre el diálogo de oferta!
                    _showOfferDialog(product);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
