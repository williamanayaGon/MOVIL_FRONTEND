// --- lib/screens/profile_screen.dart ---
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart'; // Para volver al login

class ProfileScreen extends StatelessWidget {
  final String userEmail;
  const ProfileScreen({super.key, required this.userEmail});

  void _logout(BuildContext context) async {
    // Llama al servicio para borrar el token
    await ApiService().logout();

    // Vuelve al Login y borra todas las pantallas anteriores
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mi Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                child: Icon(Icons.person, size: 50),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: Text(
                userEmail,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Divider(height: 40),
            // Aquí podrías añadir más opciones (Cambiar contraseña, etc.)
            Spacer(), // Empuja el botón al final
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(Icons.logout),
                label: Text('Cerrar Sesión'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                ),
                onPressed: () => _logout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
