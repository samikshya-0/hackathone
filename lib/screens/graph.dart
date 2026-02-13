// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'dart:math';
// import 'package:intl/intl.dart';

// class BPGraphScreen extends StatefulWidget {
//   const BPGraphScreen({Key? key}) : super(key: key);

//   @override
//   State<BPGraphScreen> createState() => _BPGraphScreenState();
// }

// class _BPGraphScreenState extends State<BPGraphScreen> {
//   List<BPReading> _bpReadings = [];
//   List<PulseReading> _pulseReadings = [];
//   String _selectedPeriod = '7 Days';

//   @override
//   void initState() {
//     super.initState();
//     _generateMockData();
//   }

//   void _generateMockData() {
//     final random = Random();
//     final now = DateTime.now();

//     _bpReadings = List.generate(30, (index) {
//       final date = now.subtract(Duration(days: 29 - index));
//       return BPReading(
//         id: 'bp_$index',
//         systolic: 110 + random.nextInt(30),
//         diastolic: 70 + random.nextInt(20),
//         measuredAt: date,
//         userId: 'user_123',
//       );
//     });

//     _pulseReadings = List.generate(30, (index) {
//       final date = now.subtract(Duration(days: 29 - index));
//       return PulseReading(
//         id: 'pulse_$index',
//         value: 65 + random.nextInt(25),
//         measuredAt: date,
//         userId: 'user_123',
//       );
//     });
//   }

//   List<BPReading> _getFilteredBPReadings() {
//     final now = DateTime.now();
//     if (_selectedPeriod == '7 Days') {
//       return _bpReadings
//           .where((r) =>
//               r.measuredAt.isAfter(now.subtract(const Duration(days: 7))))
//           .toList();
//     }
//     return _bpReadings;
//   }

//   List<PulseReading> _getFilteredPulseReadings() {
//     final now = DateTime.now();
//     if (_selectedPeriod == '7 Days') {
//       return _pulseReadings
//           .where((r) =>
//               r.measuredAt.isAfter(now.subtract(const Duration(days: 7))))
//           .toList();
//     }
//     return _pulseReadings;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.teal.shade50,
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildAppBar(),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   children: [
//                     _buildPeriodSelector(),
//                     const SizedBox(height: 24),
//                     _buildStatsCards(),
//                     const SizedBox(height: 32),
//                     _buildBPChart(),
//                     const SizedBox(height: 32),
//                     _buildPulseChart(),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ================= APP BAR =================

//   Widget _buildAppBar() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border(
//           bottom: BorderSide(color: Colors.teal.shade200),
//         ),
//       ),
//       child: Row(
//         children: [
//           IconButton(
//             icon: Icon(Icons.arrow_back_ios,
//                 color: Colors.teal.shade700, size: 22),
//             onPressed: () => Navigator.pop(context),
//           ),
//           const SizedBox(width: 8),
//           const Text(
//             'Health Analytics',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ================= PERIOD SELECTOR =================

//   Widget _buildPeriodSelector() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.teal.shade100,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: ['7 Days', '30 Days'].map((period) {
//           final isSelected = _selectedPeriod == period;
//           return Expanded(
//             child: GestureDetector(
//               onTap: () => setState(() => _selectedPeriod = period),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 decoration: BoxDecoration(
//                   color: isSelected ? Colors.white : Colors.transparent,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   period,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontWeight: FontWeight.w500,
//                     color: isSelected
//                         ? Colors.teal.shade800
//                         : Colors.teal.shade400,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   // ================= STATS CARDS =================

//   Widget _buildStatsCards() {
//     final bpData = _getFilteredBPReadings();
//     final pulseData = _getFilteredPulseReadings();

//     final avgSystolic = bpData.isEmpty
//         ? 0
//         : (bpData.map((e) => e.systolic).reduce((a, b) => a + b) /
//                 bpData.length)
//             .round();

//     final avgDiastolic = bpData.isEmpty
//         ? 0
//         : (bpData.map((e) => e.diastolic).reduce((a, b) => a + b) /
//                 bpData.length)
//             .round();

//     final avgPulse = pulseData.isEmpty
//         ? 0
//         : (pulseData.map((e) => e.value).reduce((a, b) => a + b) /
//                 pulseData.length)
//             .round();

//     return Row(
//       children: [
//         Expanded(
//           child: _buildStatCard(
//             label: 'Average BP',
//             value: '$avgSystolic/$avgDiastolic',
//             unit: 'mmHg',
//             icon: Icons.favorite_outline,
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildStatCard(
//             label: 'Average Pulse',
//             value: avgPulse.toString(),
//             unit: 'BPM',
//             icon: Icons.timeline,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStatCard({
//     required String label,
//     required String value,
//     required String unit,
//     required IconData icon,
//   }) {
//     return Container(
//       padding:
//           const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.teal.shade200),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: Colors.teal.shade700, size: 20),
//           const SizedBox(height: 12),
//           Text(
//             label,
//             style: TextStyle(
//                 fontSize: 13, color: Colors.teal.shade400),
//           ),
//           const SizedBox(height: 6),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Expanded(
//                 child: FittedBox(
//                   fit: BoxFit.scaleDown,
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     value,
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.teal.shade800,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 4),
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 2),
//                 child: Text(
//                   unit,
//                   style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.teal.shade400),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ================= BP CHART =================

//   Widget _buildBPChart() {
//     final data = _getFilteredBPReadings();
//     if (data.isEmpty) return const SizedBox();

//     List<FlSpot> systolicSpots = [];
//     List<FlSpot> diastolicSpots = [];

//     for (int i = 0; i < data.length; i++) {
//       systolicSpots.add(
//           FlSpot(i.toDouble(), data[i].systolic.toDouble()));
//       diastolicSpots.add(
//           FlSpot(i.toDouble(), data[i].diastolic.toDouble()));
//     }

//     return _chartContainer(
//       title: 'Blood Pressure Trend',
//       child: _buildLineChart(
//         data,
//         systolicSpots,
//         diastolicSpots,
//         const Color(0xFFDC2626),
//         Colors.teal.shade700,
//         40,
//         180,
//       ),
//     );
//   }

//   // ================= PULSE CHART =================

//   Widget _buildPulseChart() {
//     final data = _getFilteredPulseReadings();
//     if (data.isEmpty) return const SizedBox();

//     List<FlSpot> pulseSpots = [];

//     for (int i = 0; i < data.length; i++) {
//       pulseSpots
//           .add(FlSpot(i.toDouble(), data[i].value.toDouble()));
//     }

//     return _chartContainer(
//       title: 'Heart Rate Trend',
//       child: _buildSingleLineChart(
//         data,
//         pulseSpots,
//         Colors.teal.shade700,
//         40,
//         120,
//       ),
//     );
//   }

//   Widget _chartContainer(
//       {required String title, required Widget child}) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.teal.shade200),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: Colors.teal.shade800,
//             ),
//           ),
//           const SizedBox(height: 20),
//           SizedBox(height: 250, child: child),
//         ],
//       ),
//     );
//   }

//   Widget _buildLineChart(
//     List data,
//     List<FlSpot> spots1,
//     List<FlSpot> spots2,
//     Color color1,
//     Color color2,
//     double minY,
//     double maxY,
//   ) {
//     return LineChart(
//       LineChartData(
//         borderData: FlBorderData(show: false),
//         gridData: FlGridData(
//           drawVerticalLine: false,
//           getDrawingHorizontalLine: (_) =>
//               FlLine(color: Colors.teal.shade200, strokeWidth: 1),
//         ),
//         titlesData: _titlesData(data),
//         minX: 0,
//         maxX: (data.length - 1).toDouble(),
//         minY: minY,
//         maxY: maxY,
//         lineBarsData: [
//           LineChartBarData(
//             spots: spots1,
//             isCurved: true,
//             color: color1,
//             barWidth: 2,
//             dotData: const FlDotData(show: false),
//           ),
//           LineChartBarData(
//             spots: spots2,
//             isCurved: true,
//             color: color2,
//             barWidth: 2,
//             dotData: const FlDotData(show: false),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSingleLineChart(
//     List data,
//     List<FlSpot> spots,
//     Color color,
//     double minY,
//     double maxY,
//   ) {
//     return LineChart(
//       LineChartData(
//         borderData: FlBorderData(show: false),
//         gridData: FlGridData(
//           drawVerticalLine: false,
//           getDrawingHorizontalLine: (_) =>
//               FlLine(color: Colors.teal.shade200, strokeWidth: 1),
//         ),
//         titlesData: _titlesData(data),
//         minX: 0,
//         maxX: (data.length - 1).toDouble(),
//         minY: minY,
//         maxY: maxY,
//         lineBarsData: [
//           LineChartBarData(
//             spots: spots,
//             isCurved: true,
//             color: color,
//             barWidth: 2,
//             dotData: const FlDotData(show: false),
//           ),
//         ],
//       ),
//     );
//   }

//   FlTitlesData _titlesData(List data) {
//     return FlTitlesData(
//       rightTitles:
//           const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//       topTitles:
//           const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//       bottomTitles: AxisTitles(
//         sideTitles: SideTitles(
//           showTitles: true,
//           interval: max(1, (data.length / 5).floorToDouble()),
//           getTitlesWidget: (value, meta) {
//             if (value.toInt() < data.length) {
//               return Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   DateFormat('MM/dd')
//                       .format(data[value.toInt()].measuredAt),
//                   style: TextStyle(
//                       fontSize: 10,
//                       color: Colors.teal.shade400),
//                 ),
//               );
//             }
//             return const SizedBox();
//           },
//         ),
//       ),
//       leftTitles: AxisTitles(
//         sideTitles: SideTitles(
//           showTitles: true,
//           reservedSize: 40,
//           getTitlesWidget: (value, meta) => Text(
//             value.toInt().toString(),
//             style: TextStyle(
//                 fontSize: 11,
//                 color: Colors.teal.shade400),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ================== MODELS ==================

// class BPReading {
//   final String id;
//   final int systolic;
//   final int diastolic;
//   final DateTime measuredAt;
//   final String userId;

//   BPReading({
//     required this.id,
//     required this.systolic,
//     required this.diastolic,
//     required this.measuredAt,
//     required this.userId,
//   });
// }

// class PulseReading {
//   final String id;
//   final int value;
//   final DateTime measuredAt;
//   final String userId;

//   PulseReading({
//     required this.id,
//     required this.value,
//     required this.measuredAt,
//     required this.userId,
//   });
// }






import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BPGraphScreen extends StatefulWidget {
  final String? userId;
  
  const BPGraphScreen({Key? key, this.userId}) : super(key: key);

  @override
  State<BPGraphScreen> createState() => _BPGraphScreenState();
}

class _BPGraphScreenState extends State<BPGraphScreen> {
  List<BPReading> _bpReadings = [];
  List<PulseReading> _pulseReadings = [];
  String _selectedPeriod = '7 Days';
  bool _isLoading = true;
  String? _errorMessage;

  static const String baseUrl = 'https://unslatted-subovate-alberto.ngrok-free.dev';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await Future.wait([
        _fetchBPData(),
        _fetchPulseData(),
      ]);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchBPData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/bp/graph'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _bpReadings = data.map((item) {
            return BPReading(
              id: '', // ID not provided by API
              systolic: item['systolic'] as int,
              diastolic: item['diastolic'] as int,
              measuredAt: DateTime.parse(item['measuredAt']),
              userId: widget.userId ?? 'anonymous',
            );
          }).toList();
        });
      } else {
        throw Exception('Failed to load BP data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching BP data: $e');
      rethrow;
    }
  }

  Future<void> _fetchPulseData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/pulse/graph'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _pulseReadings = data.map((item) {
            return PulseReading(
              id: '', // ID not provided by API
              value: item['value'] as int,
              measuredAt: DateTime.parse(item['measuredAt']),
              userId: widget.userId ?? 'anonymous',
            );
          }).toList();
        });
      } else {
        throw Exception('Failed to load pulse data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching pulse data: $e');
      rethrow;
    }
  }

  List<BPReading> _getFilteredBPReadings() {
    final now = DateTime.now();
    if (_selectedPeriod == '7 Days') {
      return _bpReadings
          .where((r) =>
              r.measuredAt.isAfter(now.subtract(const Duration(days: 7))))
          .toList();
    }
    return _bpReadings;
  }

  List<PulseReading> _getFilteredPulseReadings() {
    final now = DateTime.now();
    if (_selectedPeriod == '7 Days') {
      return _pulseReadings
          .where((r) =>
              r.measuredAt.isAfter(now.subtract(const Duration(days: 7))))
          .toList();
    }
    return _pulseReadings;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Colors.teal.shade700,
                      ),
                    )
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.teal.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.teal.shade700,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _fetchData,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal.shade700,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _buildPeriodSelector(),
                              const SizedBox(height: 24),
                              _buildStatsCards(),
                              const SizedBox(height: 32),
                              _buildBPChart(),
                              const SizedBox(height: 32),
                              _buildPulseChart(),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= APP BAR =================

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.teal.shade200),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios,
                color: Colors.teal.shade700, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          const Text(
            'Health Analytics',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.refresh,
                color: Colors.teal.shade700, size: 22),
            onPressed: _fetchData,
          ),
        ],
      ),
    );
  }

  // ================= PERIOD SELECTOR =================

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.teal.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ['7 Days', '30 Days'].map((period) {
          final isSelected = _selectedPeriod == period;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  period,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: isSelected
                        ? Colors.teal.shade800
                        : Colors.teal.shade400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ================= STATS CARDS =================

  Widget _buildStatsCards() {
    final bpData = _getFilteredBPReadings();
    final pulseData = _getFilteredPulseReadings();

    final avgSystolic = bpData.isEmpty
        ? 0
        : (bpData.map((e) => e.systolic).reduce((a, b) => a + b) /
                bpData.length)
            .round();

    final avgDiastolic = bpData.isEmpty
        ? 0
        : (bpData.map((e) => e.diastolic).reduce((a, b) => a + b) /
                bpData.length)
            .round();

    final avgPulse = pulseData.isEmpty
        ? 0
        : (pulseData.map((e) => e.value).reduce((a, b) => a + b) /
                pulseData.length)
            .round();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Average BP',
            value: '$avgSystolic/$avgDiastolic',
            unit: 'mmHg',
            icon: Icons.favorite_outline,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'Average Pulse',
            value: avgPulse.toString(),
            unit: 'BPM',
            icon: Icons.timeline,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.teal.shade700, size: 20),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
                fontSize: 13, color: Colors.teal.shade400),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.teal.shade400),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= BP CHART =================

  Widget _buildBPChart() {
    final data = _getFilteredBPReadings();
    if (data.isEmpty) {
      return _chartContainer(
        title: 'Blood Pressure Trend',
        child: Center(
          child: Text(
            'No data available',
            style: TextStyle(
              color: Colors.teal.shade400,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    List<FlSpot> systolicSpots = [];
    List<FlSpot> diastolicSpots = [];

    for (int i = 0; i < data.length; i++) {
      systolicSpots.add(
          FlSpot(i.toDouble(), data[i].systolic.toDouble()));
      diastolicSpots.add(
          FlSpot(i.toDouble(), data[i].diastolic.toDouble()));
    }

    return _chartContainer(
      title: 'Blood Pressure Trend',
      child: _buildLineChart(
        data,
        systolicSpots,
        diastolicSpots,
        const Color(0xFFDC2626),
        Colors.teal.shade700,
        40,
        180,
      ),
    );
  }

  // ================= PULSE CHART =================

  Widget _buildPulseChart() {
    final data = _getFilteredPulseReadings();
    if (data.isEmpty) {
      return _chartContainer(
        title: 'Heart Rate Trend',
        child: Center(
          child: Text(
            'No data available',
            style: TextStyle(
              color: Colors.teal.shade400,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    List<FlSpot> pulseSpots = [];

    for (int i = 0; i < data.length; i++) {
      pulseSpots
          .add(FlSpot(i.toDouble(), data[i].value.toDouble()));
    }

    return _chartContainer(
      title: 'Heart Rate Trend',
      child: _buildSingleLineChart(
        data,
        pulseSpots,
        Colors.teal.shade700,
        40,
        120,
      ),
    );
  }

  Widget _chartContainer(
      {required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.teal.shade800,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(height: 250, child: child),
        ],
      ),
    );
  }

  Widget _buildLineChart(
    List data,
    List<FlSpot> spots1,
    List<FlSpot> spots2,
    Color color1,
    Color color2,
    double minY,
    double maxY,
  ) {
    return LineChart(
      LineChartData(
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: Colors.teal.shade200, strokeWidth: 1),
        ),
        titlesData: _titlesData(data),
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots1,
            isCurved: true,
            color: color1,
            barWidth: 2,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots2,
            isCurved: true,
            color: color2,
            barWidth: 2,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleLineChart(
    List data,
    List<FlSpot> spots,
    Color color,
    double minY,
    double maxY,
  ) {
    return LineChart(
      LineChartData(
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: Colors.teal.shade200, strokeWidth: 1),
        ),
        titlesData: _titlesData(data),
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  FlTitlesData _titlesData(List data) {
    return FlTitlesData(
      rightTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: max(1, (data.length / 5).floorToDouble()),
          getTitlesWidget: (value, meta) {
            if (value.toInt() < data.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  DateFormat('MM/dd')
                      .format(data[value.toInt()].measuredAt),
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.teal.shade400),
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) => Text(
            value.toInt().toString(),
            style: TextStyle(
                fontSize: 11,
                color: Colors.teal.shade400),
          ),
        ),
      ),
    );
  }
}

// ================== MODELS ==================

class BPReading {
  final String id;
  final int systolic;
  final int diastolic;
  final DateTime measuredAt;
  final String userId;

  BPReading({
    required this.id,
    required this.systolic,
    required this.diastolic,
    required this.measuredAt,
    required this.userId,
  });
}

class PulseReading {
  final String id;
  final int value;
  final DateTime measuredAt;
  final String userId;

  PulseReading({
    required this.id,
    required this.value,
    required this.measuredAt,
    required this.userId,
  });
}