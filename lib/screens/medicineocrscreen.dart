import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import '../services/medicine_csv_service.dart';

class MedicineOCRScreen extends StatefulWidget {
  const MedicineOCRScreen({super.key});

  @override
  State<MedicineOCRScreen> createState() => _MedicineOCRScreenState();
}

class _MedicineOCRScreenState extends State<MedicineOCRScreen> {
  File? _image;
  String _extractedText = '';
  List<Medicine> _matchedMedicines = [];
  bool _isProcessing = false;
  bool _csvLoaded = false;
  final ImagePicker _picker = ImagePicker();
  final MedicineCsvService _csvService = MedicineCsvService();
  final TextRecognizer _textRecognizer = TextRecognizer();

  @override
  void initState() {
    super.initState();
    _loadCsv();
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _loadCsv() async {
    try {
      await _csvService.loadMedicines();
      setState(() => _csvLoaded = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load medicine database: $e')),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _extractedText = '';
        _matchedMedicines = [];
        _isProcessing = true;
      });
      await _performOCR(File(pickedFile.path));
    }
  }

  Future<void> _performOCR(File image) async {
    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final RecognizedText recognizedText =
          await _textRecognizer.processImage(inputImage);

      final String text = recognizedText.text;

      if (text.trim().isEmpty) {
        setState(() {
          _extractedText = 'No text detected in image. Try a clearer photo.';
          _matchedMedicines = [];
          _isProcessing = false;
        });
        return;
      }

      setState(() {
        _extractedText = text;
      });

      // Search CSV for matching medicines
      final matches = _csvService.searchFromScannedText(text);

      // De-duplicate: group by medicine name, pick first (or show all strengths)
      final Map<String, List<Medicine>> grouped = {};
      for (final m in matches) {
        grouped.putIfAbsent(m.name, () => []).add(m);
      }

      setState(() {
        _matchedMedicines = matches;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _extractedText = 'Error extracting text: $e';
        _matchedMedicines = [];
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          color: Colors.teal.shade700,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Medicine Scanner",
          style: TextStyle(
            color: Colors.teal.shade700,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: !_csvLoaded
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.teal.shade700),
                  const SizedBox(height: 16),
                  const Text("Loading medicine database..."),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.teal.shade100,
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.medical_services,
                            size: 60, color: Colors.teal.shade700),
                        const SizedBox(height: 16),
                        const Text("Scan Your Medicine",
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                          "Take a photo of your medicine label or pick from gallery to identify it instantly.",
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildWhiteButton(
                        icon: Icons.photo_library_rounded,
                        label: "Gallery",
                        onTap: () => _pickImage(ImageSource.gallery),
                      ),
                      _buildWhiteButton(
                        icon: Icons.camera_alt_rounded,
                        label: "Camera",
                        onTap: () => _pickImage(ImageSource.camera),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Image preview
                  if (_image != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        _image!,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Loading
                  if (_isProcessing)
                    Column(
                      children: [
                        CircularProgressIndicator(color: Colors.teal.shade700),
                        const SizedBox(height: 12),
                        Text("Scanning text...",
                            style: TextStyle(color: Colors.teal.shade700)),
                      ],
                    ),
                  const SizedBox(height: 20),

                  // Extracted text
                  if (_extractedText.isNotEmpty && !_isProcessing)
                    _buildInfoCard(
                      title: "Extracted Text",
                      icon: Icons.text_snippet_rounded,
                      child: Text(
                        _extractedText,
                        style: const TextStyle(
                            fontSize: 14, color: Colors.black87),
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Medicine results
                  if (_matchedMedicines.isNotEmpty && !_isProcessing)
                    _buildMedicineResults(),

                  if (_extractedText.isNotEmpty &&
                      _matchedMedicines.isEmpty &&
                      !_isProcessing)
                    _buildInfoCard(
                      title: "No Match Found",
                      icon: Icons.search_off_rounded,
                      child: const Text(
                        "No matching medicine found in the database. Try scanning a clearer image of the medicine name.",
                        style:
                            TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildMedicineResults() {
    // Group by medicine name
    final Map<String, List<Medicine>> grouped = {};
    for (final m in _matchedMedicines) {
      grouped.putIfAbsent(m.name, () => []).add(m);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        final name = entry.key;
        final variants = entry.value;
        final first = variants.first;
        final strengths = variants.map((v) => v.strength).toSet().join(', ');

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.teal.shade200, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.shade100,
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Medicine name header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.medication_rounded,
                        color: Colors.teal.shade700, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                        ),
                        Text(
                          first.category,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.teal.shade400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              _detailRow(Icons.fitness_center_rounded, "Strengths", strengths),
              _detailRow(Icons.local_hospital_rounded, "Indication",
                  first.primaryIndication),
              _detailRow(
                  Icons.schedule_rounded, "Dosage", first.dosageInfo),
              _detailRow(Icons.warning_amber_rounded, "Side Effects",
                  first.sideEffects),
              _detailRow(Icons.block_rounded, "Contraindications",
                  first.contraindications),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.teal.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade700),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.shade100,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.teal.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildWhiteButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.teal.shade700),
      label: Text(label, style: TextStyle(color: Colors.teal.shade700)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onTap,
    );
  }
}

