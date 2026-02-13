import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AQIScreen extends StatefulWidget {
  const AQIScreen({Key? key}) : super(key: key);

  @override
  State<AQIScreen> createState() => _AQIScreenState();
}

class _AQIScreenState extends State<AQIScreen> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  int? _aqiValue;
  String _aqiCategory = '';
  String _locationName = '';
  Color _aqiColor = Colors.green;
  IconData _aqiIcon = Icons.sentiment_very_satisfied;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _fetchAQI();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

Future<void> _fetchAQI() async {
  try {
    // 1️⃣ Get REAL current location
    Position position = await _determinePosition();
    double lat = position.latitude;
    double lon = position.longitude;

    print("Lat: $lat , Lon: $lon");

    // 2️⃣ OpenWeatherMap API
    final apiKey = '947ecb3f750d5b92589c9d61d3ab1715';
    final url =
        'https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$apiKey';

    final response = await http.get(Uri.parse(url));

    print("Status Code: ${response.statusCode}");
    print("Body: ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      int owmAqi = data['list'][0]['main']['aqi'];
      int mappedAqi = _mapOwmAqiToNumber(owmAqi);

      setState(() {
        _aqiValue = mappedAqi;
        _locationName = "Current Location";
        _categorizeAQI(mappedAqi);
        _isLoading = false;
      });

      _animationController.forward();
    } else {
      setState(() {
        _aqiValue = null;
        _isLoading = false;
      });
    }
  } catch (e) {
    print("ERROR: $e");
    setState(() {
      _aqiValue = null;
      _isLoading = false;
    });
  }
}

// Map OpenWeatherMap AQI (1-5) to standard 0-500 scale
int _mapOwmAqiToNumber(int owmAqi) {
  switch (owmAqi) {
    case 1:
      return 50;   // Good
    case 2:
      return 100;  // Fair/Moderate
    case 3:
      return 150;  // Moderate/Unhealthy for Sensitive
    case 4:
      return 200;  // Poor/Unhealthy
    case 5:
      return 122;  // Very Poor/Hazardous
    default:
      return 0;    // Unknown
  }
}
  void _categorizeAQI(int aqi) {
    if (aqi <= 50) {
      _aqiCategory = 'Good';
      _aqiColor = Colors.green;
      _aqiIcon = Icons.sentiment_very_satisfied;
    } else if (aqi <= 100) {
      _aqiCategory = 'Moderate';
      _aqiColor = Colors.yellow.shade700;
      _aqiIcon = Icons.sentiment_satisfied;
    } else if (aqi <= 150) {
      _aqiCategory = 'Unhealthy for Sensitive Groups';
      _aqiColor = Colors.orange;
      _aqiIcon = Icons.sentiment_neutral;
    } else if (aqi <= 200) {
      _aqiCategory = 'Unhealthy';
      _aqiColor = Colors.red;
      _aqiIcon = Icons.sentiment_dissatisfied;
    } else if (aqi <= 300) {
      _aqiCategory = 'Very Unhealthy';
      _aqiColor = Colors.purple;
      _aqiIcon = Icons.sentiment_very_dissatisfied;
    } else {
      _aqiCategory = 'Hazardous';
      _aqiColor = Colors.brown;
      _aqiIcon = Icons.coronavirus;
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  backgroundColor: Colors.teal,
  elevation: 0,
  leading: IconButton(
    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
    onPressed: () {
      Navigator.pop(context);
    },)),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? _buildLoadingState()
              : _aqiValue == null
                  ? _buildErrorState()
                  : _buildAQIContent(),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade700),
          ),
          const SizedBox(height: 24),
          Text(
            'Detecting your location...',
            style: TextStyle(fontSize: 16, color: Colors.teal.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 80, color: Colors.teal.shade300),
          const SizedBox(height: 24),
          Text(
            'Unable to fetch AQI data',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal.shade800),
          ),
          const SizedBox(height: 8),
          Text(
            'Please check your location permissions',
            style: TextStyle(fontSize: 14, color: Colors.teal.shade400),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              setState(() => _isLoading = true);
              _fetchAQI();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAQIContent() {
  bool isDangerous = _aqiValue! > 150;

  return FadeTransition(
    opacity: _fadeAnimation,
    child: SingleChildScrollView( // ✅ Added scroll
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    'Air Quality Index',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,                
                            color: Colors.teal.shade800 ),                   

                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.teal.shade700),
                      const SizedBox(width: 4),
                      Text(
                        'Banepa, Kavre',
                        style: TextStyle(fontSize: 14, color: Colors.teal.shade700),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  setState(() => _isLoading = true);
                  _fetchAQI();
                },
                icon: Icon(Icons.refresh, color: Colors.teal.shade700),
              ),
            ],
          ),
          const SizedBox(height: 40),

          // AQI Display Card
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(_aqiIcon, size: 80, color: _aqiColor),
                const SizedBox(height: 16),
                Text(
                  '$_aqiValue',
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: _aqiColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _aqiColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _aqiCategory,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _aqiColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Health Recommendation Card
          if (isDangerous)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.red.shade700, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Health Alert',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Air quality is unhealthy. Avoid outdoor activities and wear a mask if going outside.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle,
                      color: Colors.green.shade700, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Air quality is satisfactory. Outdoor activities are safe.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 32),

          // AQI Scale Reference
          _buildAQIScale(),
          const SizedBox(height: 24),

          // Continue Button
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/bp-entry');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Continue to Health Monitoring',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}
  Widget _buildAQIScale() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AQI Scale Reference',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.teal.shade800),
          ),
          const SizedBox(height: 12),
          _buildScaleItem('0-50', 'Good', Colors.green),
          _buildScaleItem('51-100', 'Moderate', Colors.yellow.shade700),
          _buildScaleItem('101-150', 'Unhealthy (Sensitive)', Colors.orange),
          _buildScaleItem('151-200', 'Unhealthy', Colors.red),
          _buildScaleItem('201-300', 'Very Unhealthy', Colors.purple),
          _buildScaleItem('301+', 'Hazardous', Colors.brown),
        ],
      ),
    );
  }

  Widget _buildScaleItem(String range, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$range - $label',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
