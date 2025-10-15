import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Importa el archivo generado por FlutterFire
import 'pantallas/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AplicacionINACAP());
}

class AplicacionINACAP extends StatelessWidget {
  const AplicacionINACAP({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplicación INACAP',
      theme: ThemeData(
        primarySwatch: Colors.red,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.red),
      ),
      home: FutureBuilder(
        // Espera a que Firebase se inicialice
        future: Firebase.initializeApp(
          options: DefaultFirebaseOptions
              .currentPlatform, // Usa las opciones correctas para la plataforma actual
        ),
        builder: (context, snapshot) {
          // Si hay un error, muestra una pantalla de error
          if (snapshot.hasError) {
            print('Error al inicializar Firebase: ${snapshot.error}');
            return Scaffold(
              body: Center(child: Text('No se pudo conectar a Firebase.')),
            );
          }
          // Si la inicialización está completa, muestra el Login
          if (snapshot.connectionState == ConnectionState.done) {
            return LoginScreen();
          }
          // Mientras tanto, muestra un indicador de carga
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        },
      ),
    );
  }
}
