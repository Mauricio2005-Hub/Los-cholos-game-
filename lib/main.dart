import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/start_screen.dart';
import 'utils/device_detector.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configurar orientación a horizontal
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Detectar dispositivo al inicio
  final deviceInfo = DeviceDetector.detect();
  deviceInfo.log();
  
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
        fontFamily: 'Arial',
      ),
      home: const StartScreen(),
    );
  }
}
