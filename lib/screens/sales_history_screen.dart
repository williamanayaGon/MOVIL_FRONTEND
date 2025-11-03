// --- lib/screens/sales_history_screen.dart ---

import 'package:flutter/material.dart';
import '../models/sale_model.dart';
import '../services/api_service.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  _SalesHistoryScreenState createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final ApiService apiService = ApiService();
  late Future<List<Sale>> _salesFuture;

  @override
  void initState() {
    super.initState();
    _salesFuture = apiService.getSales();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historial de Ventas')),
      body: FutureBuilder<List<Sale>>(
        future: _salesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar ventas: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Aún no se han registrado ventas.'));
          }

          // Si todo está bien, muestra la lista
          final sales = snapshot.data!;
          return ListView.builder(
            itemCount: sales.length,
            itemBuilder: (context, index) {
              final sale = sales[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                // Usamos ExpansionTile para mostrar/ocultar los productos de la venta
                child: ExpansionTile(
                  title: Text(
                    'Venta #${sale.saleId}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Fecha: ${sale.saleDate.toLocal().toString().substring(0, 16)}\n'
                    'Total: \$${sale.totalAmount.toStringAsFixed(2)} | Vendido por: ${sale.userEmail}',
                  ),
                  // La línea 'isThreeLine: true' fue eliminada de aquí.
                  children: sale.items.map((item) {
                    return ListTile(
                      dense: true,
                      title: Text(item.productName),
                      trailing: Text(
                        '${item.quantity} x \$${item.priceAtSale.toStringAsFixed(2)}',
                      ),
                      leading: Icon(Icons.shopping_bag_outlined, size: 20),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
