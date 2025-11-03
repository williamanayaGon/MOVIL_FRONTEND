// --- lib/services/api_service.dart ---

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../models/offer_model.dart'; // <-- 1. Importa el nuevo modelo
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final String _baseUrl = "http://10.0.2.2:3000/api";
  final _storage = new FlutterSecureStorage();

  // --- HELPER 1: OBTENER TOKEN ---
  Future<String?> _getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  // --- HELPER 2: OBTENER HEADERS CON AUTORIZACIÓN ---
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  // --- FUNCIONES DE AUTH ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _storage.write(key: 'jwt_token', value: data['token']);
        return data;
      } else {
        final jsonError = json.decode(response.body);
        throw Exception(jsonError['error'] ?? 'Error desconocido');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({'email': email, 'password': password}),
      );
      if (response.statusCode != 201) {
        final jsonError = json.decode(response.body);
        throw Exception(jsonError['error'] ?? 'Error desconocido al registrar');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
  }

  // --- FUNCIONES DE PRODUCTOS ---
  Future<List<Product>> getMyProducts() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$_baseUrl/products/my-inventory'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Falló al cargar mi inventario');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Product> createProduct(
    String name,
    String desc,
    double price,
    int stock,
  ) async {
    try {
      final headers = await _getAuthHeaders();
      final body = json.encode({
        'name': name,
        'description': desc,
        'price': price,
        'stock': stock,
      });
      final response = await http.post(
        Uri.parse('$_baseUrl/products'),
        headers: headers,
        body: body,
      );
      if (response.statusCode == 201) {
        return Product.fromJson(json.decode(response.body));
      } else {
        throw Exception('Falló al crear el producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> publishProduct(int productId, bool publish) async {
    try {
      final headers = await _getAuthHeaders();
      final body = json.encode({'is_published': publish});
      final response = await http.put(
        Uri.parse('$_baseUrl/products/publish/$productId'),
        headers: headers,
        body: body,
      );
      if (response.statusCode != 200) {
        throw Exception('Falló al publicar el producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<List<dynamic>> getMarketplace() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/products/marketplace'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Falló al cargar el mercado');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // --- FUNCIONES DE VENTAS ---
  Future<List<Sale>> getSales() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$_baseUrl/sales'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((sale) => Sale.fromJson(sale)).toList();
      } else {
        throw Exception('Falló al cargar el historial de ventas');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // --- (NUEVO) FUNCIONES DE OFERTAS ---

  // 1. Crear una oferta
  Future<void> createOffer(
    int productId,
    int sellerId,
    double offerPrice,
  ) async {
    try {
      final headers = await _getAuthHeaders();
      final body = json.encode({
        'productId': productId,
        'sellerId': sellerId,
        'offerPrice': offerPrice,
      });
      final response = await http.post(
        Uri.parse('$_baseUrl/offers'),
        headers: headers,
        body: body,
      );
      if (response.statusCode != 201) {
        throw Exception('Falló al crear la oferta');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // 2. Obtener mis ofertas recibidas
  Future<List<Offer>> getReceivedOffers() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$_baseUrl/offers/received'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((offer) => Offer.fromJson(offer)).toList();
      } else {
        throw Exception('Falló al cargar las ofertas');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // 3. Aceptar una oferta
  Future<void> acceptOffer(int offerId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('$_baseUrl/offers/accept/$offerId'),
        headers: headers,
      );
      if (response.statusCode != 200) {
        throw Exception('Falló al aceptar la oferta');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // 4. Rechazar una oferta
  Future<void> rejectOffer(int offerId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('$_baseUrl/offers/reject/$offerId'),
        headers: headers,
      );
      if (response.statusCode != 200) {
        throw Exception('Falló al rechazar la oferta');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
