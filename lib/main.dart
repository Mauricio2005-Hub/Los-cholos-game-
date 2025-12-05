import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/start_screen.dart';
import 'utils/device_detector.dart';

void main() async {
  // Asegura que los bindings estén inicializados
  WidgetsFlutterBinding.ensureInitialized();
  
  // Forzar la orientación a horizontal
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Detectar dispositivo al inicio
  final deviceInfo = DeviceDetector.detect();
  deviceInfo.log();
  
  // Ejecutar la app
  runApp(const LosCholosApp());
}

class LosCholosApp extends StatelessWidget {
  const LosCholosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LOS CHOLOS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'Arial', // Usar Arial en lugar de Roboto para evitar errores de carga
        // Desactivar fuente Roboto por defecto
        useMaterial3: false,
      ),
      home: const StartScreen(),
    );
  }
}
