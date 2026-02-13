import 'package:flutter/material.dart';
import 'package:hack/screens/aqiscreen.dart';
import 'package:hack/screens/bmi_calculator_screen.dart';
import 'package:hack/screens/medicineocrscreen.dart';
import 'graph.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatingAnimation;
  late AnimationController _pulseAnimation;
  late Animation<double> _floatAnimation;

  // ✅ TEAL THEME (Same as Medicine Screen)
  final Color primaryTeal = Colors.teal.shade700;
  final Color lightTeal = Colors.teal.shade50;
  final Color mediumTeal = Colors.teal.shade400;

  @override
  void initState() {
    super.initState();

    _floatingAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _pulseAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _floatingAnimation, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatingAnimation.dispose();
    _pulseAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightTeal,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 40),
              _buildHeroSection(),
              const SizedBox(height: 40),
              _buildFeatureCards(),
              const SizedBox(height: 32),
              _buildStartButton(),
              const SizedBox(height: 24),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome Back',
              style: TextStyle(
                color: primaryTeal.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Health Monitor',
              style: TextStyle(
                color: primaryTeal,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Icon(Icons.notifications_outlined, color: primaryTeal),
      ],
    );
  }

  // ================= HERO =================
  Widget _buildHeroSection() {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: primaryTeal.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                ScaleTransition(
                  scale: Tween(begin: 0.9, end: 1.1)
                      .animate(_pulseAnimation),
                  child: Icon(Icons.favorite,
                      size: 60, color: primaryTeal),
                ),
                const SizedBox(height: 20),
                Text(
                  "Track Your Health",
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: primaryTeal),
                ),
                const SizedBox(height: 10),
                Text(
                  "Monitor air quality, medicine intake,\npulse, and BMI easily",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: primaryTeal.withOpacity(0.7)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= FEATURES =================
  Widget _buildFeatureCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Features",
          style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: primaryTeal),
        ),
        const SizedBox(height: 20),

        _buildFeatureCard(
          icon: Icons.air,
          title: "Air Quality",
          description: "Real-time AQI monitoring",
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AQIScreen()));
          },
        ),

        const SizedBox(height: 12),

        _buildFeatureCard(
          icon: Icons.medical_services,
          title: "Medicine Tracker",
          description: "Track your medicines & doses",
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MedicineOCRScreen()));
          },
        ),

        const SizedBox(height: 12),

        _buildFeatureCard(
          icon: Icons.calculate,
          title: "BMI Calculator",
          description: "Calculate body mass index",
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const BMICalculatorScreen()));
          },
        ),

        const SizedBox(height: 12),

        _buildFeatureCard(
          icon: Icons.show_chart,
          title: "Health Charts",
          description: "BP & Pulse trends",
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const BPGraphScreen()));
          },
        ),

        const SizedBox(height: 12),

        // _buildFeatureCard(
        //   icon: Icons.dashboard_rounded,
        //   title: "Dashboard",
        //   description: "Overview & quick actions",
        //   onTap: () {
        //     Navigator.push(context,
        //         MaterialPageRoute(builder: (_) => const DashboardScreen()));
        //   },
        // ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primaryTeal.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: mediumTeal, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: primaryTeal,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                color: primaryTeal.withOpacity(0.6), size: 16),
          ],
        ),
      ),
    );
  }

  // ================= START BUTTON =================
  Widget _buildStartButton() {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AQIScreen()));
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryTeal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
      ),
      child: const Text(
        "Start Health Check",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  // ================= FOOTER =================
  Widget _buildFooter() {
    return Center(
      child: Text(
        "Your health, our priority",
        style: TextStyle(
            color: primaryTeal.withOpacity(0.7),
            fontStyle: FontStyle.italic),
      ),
    );
  }
}
