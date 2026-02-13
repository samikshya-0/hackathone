import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pulse Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.teal.shade50,
        fontFamily: 'SF Pro Display',
      ),
      home: const PulseEntryScreen(),
    );
  }
}

/// ----------------- MODEL -----------------
class PulseModel {
  int? value;
  String? userId;
  String? measuredAt;

  PulseModel({this.value, this.userId, this.measuredAt});

  PulseModel.fromJson(Map<String, dynamic> json) {
    value = json['value'];
    userId = json['userId'];
    measuredAt = json['measuredAt'];
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'userId': userId,
      'measuredAt': measuredAt,
    };
  }
}

/// ----------------- PULSE CATEGORY -----------------
enum PulseCategory {
  low,
  normal,
  elevated,
  high,
  veryHigh,
}

class PulseCategoryHelper {
  static PulseCategory getCategory(int bpm) {
    if (bpm < 60) return PulseCategory.low;
    if (bpm >= 60 && bpm <= 100) return PulseCategory.normal;
    if (bpm > 100 && bpm <= 120) return PulseCategory.elevated;
    if (bpm > 120 && bpm <= 150) return PulseCategory.high;
    return PulseCategory.veryHigh;
  }

  static String getLabel(PulseCategory category) {
    switch (category) {
      case PulseCategory.low:
        return 'Low';
      case PulseCategory.normal:
        return 'Normal';
      case PulseCategory.elevated:
        return 'Elevated';
      case PulseCategory.high:
        return 'High';
      case PulseCategory.veryHigh:
        return 'Very High';
    }
  }

  static String getDescription(PulseCategory category) {
    switch (category) {
      case PulseCategory.low:
        return 'Below 60 BPM';
      case PulseCategory.normal:
        return '60-100 BPM';
      case PulseCategory.elevated:
        return '101-120 BPM';
      case PulseCategory.high:
        return '121-150 BPM';
      case PulseCategory.veryHigh:
        return 'Above 150 BPM';
    }
  }

  static Color getColor(PulseCategory category) {
    switch (category) {
      case PulseCategory.low:
        return const Color(0xFF64B5F6);
      case PulseCategory.normal:
        return const Color(0xFF66BB6A);
      case PulseCategory.elevated:
        return const Color(0xFFFFB74D);
      case PulseCategory.high:
        return const Color(0xFFFF8A65);
      case PulseCategory.veryHigh:
        return const Color.fromARGB(255, 237, 32, 28);
    }
  }

  static IconData getIcon(PulseCategory category) {
    switch (category) {
      case PulseCategory.low:
        return Icons.trending_down;
      case PulseCategory.normal:
        return Icons.favorite;
      case PulseCategory.elevated:
        return Icons.trending_up;
      case PulseCategory.high:
        return Icons.warning_amber_rounded;
      case PulseCategory.veryHigh:
        return Icons.emergency;
    }
  }
}

/// ----------------- SCREEN -----------------
class PulseEntryScreen extends StatefulWidget {
  const PulseEntryScreen({Key? key}) : super(key: key);

  @override
  State<PulseEntryScreen> createState() => _PulseEntryScreenState();
}

class _PulseEntryScreenState extends State<PulseEntryScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _pulseController = TextEditingController();
  bool _isLoading = false;
  int? _currentPulse;
  bool _hasSubmitted = false; // Track if submit button was clicked
  late AnimationController _heartbeatController;

  final String userId = "075e5bb3-c0ad-4c29-a56f-613680b29940";

  @override
  void initState() {
    super.initState();
    _heartbeatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _heartbeatController.dispose();
    super.dispose();
  }
  void _submitPulse() async {
    if (_pulseController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a pulse value'),
          backgroundColor: Colors.teal.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final int pulseValue = int.tryParse(_pulseController.text) ?? 0;
    if (pulseValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid pulse value'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Update the display with the entered value
    setState(() {
      _currentPulse = pulseValue;
      _hasSubmitted = true;
      _isLoading = true;
    });

    // Simulate loading for demo effect
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _isLoading = false);

    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✓ Pulse recorded successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = _currentPulse != null
        ? PulseCategoryHelper.getCategory(_currentPulse!)
        : null;

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.shade400, Colors.teal.shade700],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.monitor_heart, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Pulse Monitor',
              style: TextStyle(
                color: Colors.teal.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact Pulse Display Card - Only shown after submit
            if (_hasSubmitted && _currentPulse != null)
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      PulseCategoryHelper.getColor(category!),
                      PulseCategoryHelper.getColor(category).withOpacity(0.7)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: PulseCategoryHelper.getColor(category).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Heart Icon
                    ScaleTransition(
                      scale: Tween<double>(begin: 1.0, end: 1.2).animate(
                        CurvedAnimation(
                          parent: _heartbeatController,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: Icon(
                        PulseCategoryHelper.getIcon(category),
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    
                    // BPM Value
                    Column(
                      children: [
                        Text(
                          _currentPulse.toString(),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                        const Text(
                          'BPM',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    
                    // Category Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            PulseCategoryHelper.getLabel(category),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            PulseCategoryHelper.getDescription(category),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Input Card with enhanced styling
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.shade700.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.teal.shade400, Colors.teal.shade700],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.edit_note,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Enter Your Pulse',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _pulseController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade800,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter BPM',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 20,
                      ),
                      prefixIcon: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade700.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.monitor_heart,
                          size: 24,
                          color: Colors.teal.shade700,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.teal.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(
                          color: Colors.teal.shade700,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal.shade400, Colors.teal.shade700],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.teal.shade700.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: _isLoading
                        ? const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: _submitPulse,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.send_rounded, size: 22),
                                SizedBox(width: 10),
                                Text(
                                  'Submit Pulse',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Pulse Range Guide with enhanced styling
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade700.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.info_outline,
                          color: Colors.teal.shade700,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Pulse Rate Guide',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildPulseRangeItem(
                    PulseCategory.low,
                    'Bradycardia',
                  ),
                  const SizedBox(height: 12),
                  _buildPulseRangeItem(
                    PulseCategory.normal,
                    'Resting Heart Rate',
                  ),
                  const SizedBox(height: 12),
                  _buildPulseRangeItem(
                    PulseCategory.elevated,
                    'Slightly Elevated',
                  ),
                  const SizedBox(height: 12),
                  _buildPulseRangeItem(
                    PulseCategory.high,
                    'Tachycardia',
                  ),
                  const SizedBox(height: 12),
                  _buildPulseRangeItem(
                    PulseCategory.veryHigh,
                    'Consult Doctor',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // User ID with enhanced styling
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  // children: [
                  //   Icon(Icons.person_outline, size: 14, color: Colors.grey[400]),
                  //   const SizedBox(width: 6),
                  //   // Text(
                  //   //   'User: ${userId.substring(0, 8)}...',
                  //   //   style: TextStyle(
                  //   //     fontSize: 12,
                  //   //     color: Colors.grey[500],
                  //   //     fontWeight: FontWeight.w500,
                  //   //   ),
                  //   // ),
                  // ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPulseRangeItem(PulseCategory category, String label) {
    final isActive = _hasSubmitted &&
        _currentPulse != null &&
        PulseCategoryHelper.getCategory(_currentPulse!) == category;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isActive
            ? PulseCategoryHelper.getColor(category).withOpacity(0.1)
            : Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? PulseCategoryHelper.getColor(category)
              : Colors.grey.shade200,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: PulseCategoryHelper.getColor(category).withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              PulseCategoryHelper.getIcon(category),
              color: PulseCategoryHelper.getColor(category),
              size: 22,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                    color: Colors.teal.shade800,
                  ),
                ),
                Text(
                  PulseCategoryHelper.getDescription(category),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: PulseCategoryHelper.getColor(category),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }
}
