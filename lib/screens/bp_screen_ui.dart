// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:hack/services/api_services.dart';
// import 'package:hack/services/health_services.dart';
// import 'package:intl/intl.dart';


// class BPEntryScreen extends StatefulWidget {
//   const BPEntryScreen({Key? key}) : super(key: key);

//   @override
//   State<BPEntryScreen> createState() => _BPEntryScreenState();
// }

// class _BPEntryScreenState extends State<BPEntryScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _systolicController = TextEditingController();
//   final _diastolicController = TextEditingController();

//   final HealthService _healthService = HealthService();
//   final ApiService _apiService = ApiService();

//   String? _category;
//   Color _categoryColor = Colors.grey;
//   bool _loading = false;

//   void _calculateCategory() {
//     if (_systolicController.text.isEmpty ||
//         _diastolicController.text.isEmpty) return;

//     int sys = int.parse(_systolicController.text);
//     int dia = int.parse(_diastolicController.text);

//     setState(() {
//       if (sys > 180 || dia > 120) {
//         _category = "Hypertensive Crisis";
//         _categoryColor = Colors.deepPurple;
//       } else if (sys >= 140 || dia >= 90) {
//         _category = "Hypertension Stage 2";
//         _categoryColor = Colors.red;
//       } else if (sys >= 130 || dia >= 80) {
//         _category = "Hypertension Stage 1";
//         _categoryColor = Colors.orange;
//       } else if (sys >= 120 && dia < 80) {
//         _category = "Elevated";
//         _categoryColor = Colors.amber;
//       } else {
//         _category = "Normal";
//         _categoryColor = Colors.green;
//       }
//     });
//   }

//   Future<void> _syncFromDevice() async {
//     setState(() => _loading = true);

//     bool granted = await _healthService.requestPermission();

//     if (!granted) {
//       setState(() => _loading = false);
//       _showSnack("Permission denied");
//       return;
//     }

//     final data = await _healthService.fetchLatestVitals();

//     if (data != null) {
//       _systolicController.text = data["systolic"].toString();
//       _diastolicController.text = data["diastolic"].toString();
//       _calculateCategory();
//       _showSnack("Synced from device");
//     } else {
//       _showSnack("No BP data found");
//     }

//     setState(() => _loading = false);
//   }

//   Future<void> _saveData() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _loading = true);

//     try {
//       await _apiService.sendVitals(
//         systolic: int.parse(_systolicController.text),
//         diastolic: int.parse(_diastolicController.text),
//         pulse: 0,
//         token: "USER_AUTH_TOKEN",
//       );

//       _showSnack("Data sent to server");
//     } catch (e) {
//       _showSnack("Error sending data");
//     }

//     setState(() => _loading = false);
//   }

//   void _showSnack(String message) {
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(message)));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final date =
//         DateFormat('MMM dd, yyyy – hh:mm a').format(DateTime.now());

//     return Scaffold(
//       appBar: AppBar(title: const Text("Blood Pressure")),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(20),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     Text(date,
//                         style: const TextStyle(color: Colors.grey)),
//                     const SizedBox(height: 20),

//                     TextFormField(
//                       controller: _systolicController,
//                       keyboardType: TextInputType.number,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly
//                       ],
//                       decoration: const InputDecoration(
//                           labelText: "Systolic (mmHg)"),
//                       onChanged: (_) => _calculateCategory(),
//                       validator: (v) =>
//                           v!.isEmpty ? "Required" : null,
//                     ),
//                     const SizedBox(height: 16),

//                     TextFormField(
//                       controller: _diastolicController,
//                       keyboardType: TextInputType.number,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly
//                       ],
//                       decoration: const InputDecoration(
//                           labelText: "Diastolic (mmHg)"),
//                       onChanged: (_) => _calculateCategory(),
//                       validator: (v) =>
//                           v!.isEmpty ? "Required" : null,
//                     ),

//                     const SizedBox(height: 20),

//                     if (_category != null)
//                       Text(
//                         _category!,
//                         style: TextStyle(
//                           color: _categoryColor,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),

//                     const SizedBox(height: 30),

//                     ElevatedButton(
//                       onPressed: _syncFromDevice,
//                       child: const Text("Sync From Watch"),
//                     ),

//                     const SizedBox(height: 12),

//                     ElevatedButton(
//                       onPressed: _saveData,
//                       child: const Text("Save to Backend"),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }
