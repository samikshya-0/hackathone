// import 'package:flutter/material.dart';
// import 'package:hack/screens/graph.dart';
// import 'package:intl/intl.dart';
// import 'dart:math';

// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({Key? key}) : super(key: key);

//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> {
//   List<BPReading> _recentReadings = [];
//   String _userName = "John";
  
//   @override
//   void initState() {
//     super.initState();
//     _loadRecentReadings();
//   }

//   void _loadRecentReadings() {
//     final random = Random();
//     final now = DateTime.now();
    
//     // Generate last 5 readings
//     _recentReadings = List.generate(5, (index) {
//       return BPReading(
//         systolic: 110 + random.nextInt(30),
//         diastolic: 70 + random.nextInt(20),
//         pulse: 65 + random.nextInt(25),
//         timestamp: now.subtract(Duration(days: index)),
//       );
//     });
//   }

//   String _getGreeting() {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return 'Good Morning';
//     if (hour < 17) return 'Good Afternoon';
//     return 'Good Evening';
//   }

//   String _getBPStatus(int systolic, int diastolic) {
//     if (systolic < 120 && diastolic < 80) return 'Normal';
//     if (systolic < 130 && diastolic < 80) return 'Elevated';
//     if (systolic < 140 || diastolic < 90) return 'High BP (Stage 1)';
//     return 'High BP (Stage 2)';
//   }

//   Color _getBPColor(int systolic, int diastolic) {
//     if (systolic < 120 && diastolic < 80) return const Color(0xFF66BB6A);
//     if (systolic < 130 && diastolic < 80) return const Color(0xFFFFA726);
//     if (systolic < 140 || diastolic < 90) return const Color(0xFFFF7043);
//     return const Color(0xFFEF5350);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildHeader(),
//             Expanded(
//               child: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildLatestReading(),
//                     const SizedBox(height: 24),
//                     _buildQuickStats(),
//                     const SizedBox(height: 24),
//                     _buildQuickActions(),
//                     const SizedBox(height: 24),
//                     _buildRecentReadings(),
//                     const SizedBox(height: 24),
//                     _buildHealthTips(),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFFE91E63), Color(0xFFFF6090)],
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFFE91E63).withOpacity(0.3),
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               CircleAvatar(
//                 radius: 25,
//                 backgroundColor: Colors.white.withOpacity(0.3),
//                 child: Text(
//                   _userName[0].toUpperCase(),
//                   style: const TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       '${_getGreeting()}, $_userName!',
//                       style: const TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     Text(
//                       DateFormat('EEEE, MMMM dd').format(DateTime.now()),
//                       style: const TextStyle(
//                         fontSize: 13,
//                         color: Colors.white70,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLatestReading() {
//     if (_recentReadings.isEmpty) return const SizedBox();
    
//     final latest = _recentReadings.first;
//     final status = _getBPStatus(latest.systolic, latest.diastolic);
//     final statusColor = _getBPColor(latest.systolic, latest.diastolic);

//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [statusColor, statusColor.withOpacity(0.8)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: statusColor.withOpacity(0.3),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Text(
//                 'Latest Reading',
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.white70,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               const Spacer(),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.3),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   status,
//                   style: const TextStyle(
//                     fontSize: 12,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Blood Pressure',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.white70,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       '${latest.systolic}/${latest.diastolic}',
//                       style: const TextStyle(
//                         fontSize: 48,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                         height: 1,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     const Text(
//                       'mmHg',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.white70,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Column(
//                   children: [
//                     const Icon(Icons.favorite, color: Colors.white, size: 28),
//                     const SizedBox(height: 8),
//                     Text(
//                       '${latest.pulse}',
//                       style: const TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const Text(
//                       'BPM',
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: Colors.white70,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               const Icon(Icons.access_time, color: Colors.white70, size: 16),
//               const SizedBox(width: 6),
//               Text(
//                 DateFormat('MMM dd, yyyy • hh:mm a').format(latest.timestamp),
//                 style: const TextStyle(
//                   fontSize: 12,
//                   color: Colors.white70,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickStats() {
//     final avgSystolic = _recentReadings.isEmpty ? 0 : 
//         (_recentReadings.map((e) => e.systolic).reduce((a, b) => a + b) / _recentReadings.length).round();
//     final avgDiastolic = _recentReadings.isEmpty ? 0 : 
//         (_recentReadings.map((e) => e.diastolic).reduce((a, b) => a + b) / _recentReadings.length).round();
//     final avgPulse = _recentReadings.isEmpty ? 0 : 
//         (_recentReadings.map((e) => e.pulse).reduce((a, b) => a + b) / _recentReadings.length).round();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'This Week',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF2D3748),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: _buildQuickStatCard(
//                 'Avg BP',
//                 '$avgSystolic/$avgDiastolic',
//                 'mmHg',
//                 Icons.favorite_border,
//                 const Color(0xFFE91E63),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _buildQuickStatCard(
//                 'Avg Pulse',
//                 '$avgPulse',
//                 'BPM',
//                 Icons.monitor_heart_outlined,
//                 const Color(0xFF667EEA),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _buildQuickStatCard(
//                 'Readings',
//                 '${_recentReadings.length}',
//                 'total',
//                 Icons.bar_chart,
//                 const Color(0xFF11998E),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildQuickStatCard(String label, String value, String unit, IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: color, size: 20),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//           Text(
//             unit,
//             style: TextStyle(
//               fontSize: 9,
//               color: Colors.grey.shade500,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11,
//               color: Colors.grey.shade600,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickActions() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Quick Actions',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF2D3748),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: _buildActionCard(
//                 'Add Reading',
//                 Icons.add_circle_outline,
//                 const Color(0xFFE91E63),
//                 () {},
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
            
//               child: _buildActionCard(
//                 'View Charts',
//                 Icons.show_chart,
//                 const Color(0xFF667EEA),
                
//                 () {     Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => const BPGraphScreen()),
        
//       );},
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: _buildActionCard(
//                 'Medications',
//                 Icons.medical_services_outlined,
//                 const Color(0xFF11998E),
//                 () {},
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _buildActionCard(
//                 'Export Data',
//                 Icons.download,
//                 const Color(0xFFFFA726),
//                 () {},
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildActionCard(String label, IconData icon, Color color, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: color.withOpacity(0.3)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(icon, color: color, size: 22),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey.shade800,
//                 ),
//               ),
//             ),
//             Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRecentReadings() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               'Recent Readings',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF2D3748),
//               ),
//             ),
//             TextButton(
//               onPressed: () {},
//               child: const Text(
//                 'View All',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Color(0xFFE91E63),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: ListView.separated(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: _recentReadings.take(3).length,
//             separatorBuilder: (context, index) => Divider(
//               height: 1,
//               color: Colors.grey.shade200,
//             ),
//             itemBuilder: (context, index) {
//               final reading = _recentReadings[index];
//               final status = _getBPStatus(reading.systolic, reading.diastolic);
//               final statusColor = _getBPColor(reading.systolic, reading.diastolic);
              
//               return Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: statusColor.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(Icons.favorite, color: statusColor, size: 22),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             '${reading.systolic}/${reading.diastolic} mmHg',
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Color(0xFF2D3748),
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             DateFormat('MMM dd, yyyy • hh:mm a').format(reading.timestamp),
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: Colors.grey.shade600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                           decoration: BoxDecoration(
//                             color: statusColor.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           child: Text(
//                             status,
//                             style: TextStyle(
//                               fontSize: 10,
//                               fontWeight: FontWeight.bold,
//                               color: statusColor,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           children: [
//                             Icon(Icons.favorite, size: 12, color: Colors.grey.shade400),
//                             const SizedBox(width: 4),
//                             Text(
//                               '${reading.pulse} BPM',
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 color: Colors.grey.shade600,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildHealthTips() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.blue.shade50, Colors.purple.shade50],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.blue.shade100),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFFE91E63), Color(0xFFFF6090)],
//                   ),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Icons.tips_and_updates, color: Colors.white, size: 20),
//               ),
//               const SizedBox(width: 12),
//               const Text(
//                 'Health Tips',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF2D3748),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           _buildTipItem('💧', 'Stay hydrated - drink 8 glasses of water daily'),
//           _buildTipItem('🚶', 'Walk for at least 30 minutes every day'),
//           _buildTipItem('🧘', 'Practice stress management techniques'),
//           _buildTipItem('🥗', 'Eat a balanced diet low in sodium'),
//         ],
//       ),
//     );
//   }

//   Widget _buildTipItem(String emoji, String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(emoji, style: const TextStyle(fontSize: 18)),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               text,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: Colors.grey.shade800,
//                 height: 1.4,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Model
// class BPReading {
//   final int systolic;
//   final int diastolic;
//   final int pulse;
//   final DateTime timestamp;

//   BPReading({
//     required this.systolic,
//     required this.diastolic,
//     required this.pulse,
//     required this.timestamp,
//   });
// }