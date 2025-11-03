// --- lib/screens/login_screen.dart ---

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'register_screen.dart'; // Import para la pantalla de registro
import 'home_screen.dart'; // Import para el nuevo Dashboard

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores para leer el texto de los campos
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ApiService apiService = ApiService(); // Instancia del servicio

  bool _isLoading = false;

  void _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Llama al método login (ahora devuelve un Map)
      final response = await apiService.login(
        _emailController.text,
        _passwordController.text,
      );

      // 2. Extrae los datos
      // final String token = response['token']; // (Aquí guardaríamos el token para el futuro)
      final Map<String, dynamic> user = response['user'];
      final String userEmail = user['email']; // ¡El email que necesitamos!

      // Verificación de BuildContext (Buena práctica)
      if (!context.mounted) return;

      // 3. Navega a la NUEVA pantalla HomeScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          // ¡Le pasamos el email al constructor de HomeScreen!
          builder: (context) => HomeScreen(userEmail: userEmail),
        ),
      );
    } catch (e) {
      // 4. Si falla, muestra un error
      setState(() {
        _isLoading = false;
      });

      // Verificación de BuildContext (Buena práctica)
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al iniciar sesión: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          // Añadido para evitar overflow si el teclado es grande
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Mi Tienda',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 40),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true, // Oculta la contraseña
              ),
              SizedBox(height: 30),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50), // Botón grande
                      ),
                      onPressed: _login, // Llama a la función _login
                      child: Text(
                        'Iniciar Sesión',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),

              SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  // Navegamos a la pantalla de registro
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterScreen()),
                  );
                },
                child: Text('¿No tienes cuenta? Regístrate aquí'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
