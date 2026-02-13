import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';

class Medicine {
  final int id;
  final String name;
  final String strength;
  final String category;
  final String primaryIndication;
  final String dosageInfo;
  final String sideEffects;
  final String contraindications;

  Medicine({
    required this.id,
    required this.name,
    required this.strength,
    required this.category,
    required this.primaryIndication,
    required this.dosageInfo,
    required this.sideEffects,
    required this.contraindications,
  });

  factory Medicine.fromCsvRow(List<dynamic> row) {
    return Medicine(
      id: int.tryParse(row[0].toString()) ?? 0,
      name: row[1].toString().trim(),
      strength: row[2].toString().trim(),
      category: row[3].toString().trim(),
      primaryIndication: row[4].toString().trim(),
      dosageInfo: row[5].toString().trim(),
      sideEffects: row[6].toString().trim(),
      contraindications: row[7].toString().trim(),
    );
  }
}

class MedicineCsvService {
  static final MedicineCsvService _instance = MedicineCsvService._internal();
  factory MedicineCsvService() => _instance;
  MedicineCsvService._internal();

  List<Medicine> _medicines = [];
  bool _isLoaded = false;

  /// Load and parse the CSV file from assets
  Future<void> loadMedicines() async {
    if (_isLoaded) return;

    try {
      final csvString =
          await rootBundle.loadString('medical_medicines_450.csv');
      final List<List<dynamic>> rows =
          const CsvToListConverter().convert(csvString, eol: '\n');

      // Skip header row
      _medicines = rows
          .skip(1)
          .where((row) => row.length >= 8)
          .map((row) => Medicine.fromCsvRow(row))
          .toList();

      _isLoaded = true;
    } catch (e) {
      _medicines = [];
      _isLoaded = false;
      rethrow;
    }
  }

  /// Get all unique medicine names
  List<String> get allMedicineNames =>
      _medicines.map((m) => m.name).toSet().toList()..sort();

  /// Search medicines by matching scanned text against medicine names.
  /// Returns all matching medicines sorted by best match.
  List<Medicine> searchFromScannedText(String scannedText) {
    if (_medicines.isEmpty) return [];

    final normalizedText = scannedText.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final words = normalizedText
        .split(RegExp(r'[^a-zA-Z0-9]+'))
        .where((w) => w.length > 2)
        .toSet();

    // Collect all unique medicine names
    final uniqueNames = <String>{};
    for (final m in _medicines) {
      uniqueNames.add(m.name.toLowerCase());
    }

    // Find which medicine names appear in the scanned text
    final matchedNames = <String>[];
    for (final name in uniqueNames) {
      // Check if the medicine name appears in the full text OR any word matches
      if (normalizedText.contains(name) || words.contains(name)) {
        matchedNames.add(name);
      }
    }

    if (matchedNames.isEmpty) {
      // Fuzzy fallback: check if any word in text is a substring of a medicine name
      // or vice versa (handles partial OCR matches)
      for (final name in uniqueNames) {
        for (final word in words) {
          if (word.length >= 4 &&
              (name.contains(word) || word.contains(name))) {
            matchedNames.add(name);
            break;
          }
        }
      }
    }

    // Return all medicine entries (all strengths) that match
    return _medicines
        .where((m) => matchedNames.contains(m.name.toLowerCase()))
        .toList();
  }

  /// Search medicine by exact name
  List<Medicine> searchByName(String name) {
    final normalizedName = name.toLowerCase().trim();
    return _medicines
        .where((m) => m.name.toLowerCase() == normalizedName)
        .toList();
  }

  /// Search medicine by partial name
  List<Medicine> searchByPartialName(String query) {
    final normalizedQuery = query.toLowerCase().trim();
    if (normalizedQuery.isEmpty) return [];
    return _medicines
        .where((m) => m.name.toLowerCase().contains(normalizedQuery))
        .toList();
  }
}
