// --- lib/screens/inventory_screen.dart ---

import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'add_product_screen.dart'; // <-- 1. Importa la nueva pantalla

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final ApiService apiService = ApiService();
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Carga mis productos
  void _loadProducts() {
    setState(() {
      _productsFuture = apiService
          .getMyProducts(); // <-- 2. Llama a la nueva función
    });
  }

  // Lógica para publicar/despublicar
  void _togglePublish(Product product) async {
    try {
      await apiService.publishProduct(product.id, !product.isPublished);
      // Muestra un snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            product.isPublished
                ? 'Producto quitado del mercado'
                : 'Producto publicado en el mercado',
          ),
          backgroundColor: Colors.green,
        ),
      );
      _loadProducts(); // Recarga la lista
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mi Inventario')),
      // --- 3. AÑADE UN BOTÓN FLOTANTE ---
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navega a la pantalla de añadir y espera a que vuelva
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProductScreen()),
          );
          // Si vuelve con 'true', recarga la lista
          if (result == true) {
            _loadProducts();
          }
        },
        tooltip: 'Añadir Producto',
        child: Icon(Icons.add),
      ),
      body: Center(
        child: FutureBuilder<List<Product>>(
          future: _productsFuture,
          builder: (context, snapshot) {
            // ... (tu código de CircularProgressIndicator, Error, etc. es igual)
            if (snapshot.connectionState == ConnectionState.waiting) {
              /* ... */
            }
            if (snapshot.hasError) {
              /* ... */
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Text('No tienes productos. ¡Añade uno!');
            }

            // 4. Muestra la lista de productos
            final products = snapshot.data!;
            return ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                      'Stock: ${product.stock} | Publicado: ${product.isPublished ? "Sí" : "No"}',
                    ),
                    trailing: Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    // --- 5. AÑADE LÓGICA DE PUBLICAR ---
                    onTap: () {
                      // Muestra un diálogo de confirmación
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('Publicar Producto'),
                          content: Text(
                            product.isPublished
                                ? '¿Quieres quitar este producto del mercado?'
                                : '¿Quieres publicar este producto en el mercado?',
                          ),
                          actions: [
                            TextButton(
                              child: Text('Cancelar'),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                            TextButton(
                              child: Text(
                                product.isPublished ? 'Quitar' : 'Publicar',
                              ),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _togglePublish(product); // Llama a la función
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
