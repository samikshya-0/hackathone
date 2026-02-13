// import 'package:flutter/material.dart';

// class VitalsEntryScreen extends StatefulWidget {
//   const VitalsEntryScreen({Key? key}) : super(key: key);
//   @override State<VitalsEntryScreen> createState() => _VitalsEntryScreenState();
// }

// class _VitalsEntryScreenState extends State<VitalsEntryScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _sysCtrl = TextEditingController();
//   final _diaCtrl = TextEditingController();
//   final _pulseCtrl = TextEditingController();
//   bool _saving = false;

//   Future<void> _saveVitals() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _saving = true);
//     try {
//       await VitalsAPI.postVitals(
//         systolic: int.parse(_sysCtrl.text),
//         diastolic: int.parse(_diaCtrl.text),
//         pulse: int.parse(_pulseCtrl.text),
//       );
//       Navigator.pushReplacementNamed(context, '/dashboard');
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to save: $e')),
//       );
//     } finally {
//       setState(() => _saving = false);
//     }
//   }

//   @override
//   void dispose() {
//     _sysCtrl.dispose();
//     _diaCtrl.dispose();
//     _pulseCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Enter BP & Pulse')),
//       body: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Form(
//           key: _formKey,
//           child: Column(children: [
//             TextFormField(
//               controller: _sysCtrl,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText:Systolic BP (mm Hg)'),
//               validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
//             ),
//             TextFormField(
//               controller: _diaCtrl,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText: 'Diastolic BP (mm Hg)'),
//               validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
//             ),
//             TextFormField(
//               controller: _pulseCtrl,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText: 'Pulse (bpm)'),
//               validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
//             ),
//             const SizedBox(height: 30),
//             _saving
//                 ? const CircularProgressIndicator()
//                 : ElevatedButton(onPressed: _saveVitals, child: const Text('Save')),
//           ]),
//         ),
//       ),
//     );
//   }
// }
