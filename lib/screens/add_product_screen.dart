// --- lib/screens/add_product_screen.dart ---

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  // Controladores
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  bool _isLoading = false;

  void _submitForm() async {
    // Valida el formulario
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await apiService.createProduct(
          _nameController.text,
          _descController.text,
          double.parse(_priceController.text),
          int.parse(_stockController.text),
        );

        // Si tiene éxito, vuelve a la pantalla anterior enviando 'true'
        Navigator.pop(context, true);
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear producto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Añadir Nuevo Producto')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre del Producto',
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Campo requerido'
                          : null,
                    ),
                    TextFormField(
                      controller: _descController,
                      decoration: InputDecoration(labelText: 'Descripción'),
                    ),
                    TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'Precio (ej: 10.99)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Campo requerido';
                        if (double.tryParse(value) == null)
                          return 'Ingrese un número válido';
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _stockController,
                      decoration: InputDecoration(labelText: 'Stock (ej: 50)'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Campo requerido';
                        if (int.tryParse(value) == null)
                          return 'Ingrese un número entero';
                        return null;
                      },
                    ),
                    SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _submitForm,
                      child: Text('Guardar Producto'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
