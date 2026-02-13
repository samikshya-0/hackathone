import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hack/screens/aqiscreen.dart';
import 'package:hack/screens/bmi_calculator_screen.dart';
import 'package:hack/screens/graph.dart';
import 'package:hack/screens/homepage.dart';
import 'package:hack/screens/monitor.dart';
import 'package:hack/screens/dashboard_screen.dart';
import 'package:hack/screens/login.dart';
import 'package:hack/screens/pulse_entry.dart';
import 'package:hack/screens/signup.dart';
import 'package:hack/widgets/splashscreen.dart';
Future<Position> getCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }
  }
  if (permission == LocationPermission.deniedForever) {
    return Future.error('Location permissions are permanently denied.');
  }
  return await Geolocator.getCurrentPosition();
}
void main() {
  runApp(const HealthPreventApp());
}

class HealthPreventApp extends StatelessWidget {
  const HealthPreventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Preventive Health',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),

  // home:SplashScreen(),
//home:LoginScreen(),
 home: const HomeScreen(),
       // home: const BMICalculatorScreen (),
      // home: const PulseEntryScreen(),
    );
  }
}
