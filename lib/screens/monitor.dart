
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

// Main Screen with Bottom Navigation
class BPMonitorApp extends StatefulWidget {
  const BPMonitorApp({Key? key}) : super(key: key);

  @override
  State<BPMonitorApp> createState() => _BPMonitorAppState();
}

class _BPMonitorAppState extends State<BPMonitorApp> {
  int _currentIndex = 0;
  bool _isDarkMode = false;

  final List<Widget> _screens = [
    const BPEntryScreen(),
    const HistoryScreen(),
    const InsightsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? _darkTheme : _lightTheme,
      home: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.teal.shade700,
            unselectedItemColor: Colors.grey,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Entry'),
              BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
              BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Insights'),
              BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }

  ThemeData get _lightTheme => ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.teal.shade50,
        brightness: Brightness.light,
      );

  ThemeData get _darkTheme => ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        brightness: Brightness.dark,
      );
}

// Enhanced BP Entry Screen
class BPEntryScreen extends StatefulWidget {
  const BPEntryScreen({Key? key}) : super(key: key);

  @override
  State<BPEntryScreen> createState() => _BPEntryScreenState();
}

class _BPEntryScreenState extends State<BPEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _pulseController = TextEditingController();
  final _notesController = TextEditingController();
  
  bool _isSaving = false;
  String? _bpCategory;
  Color _categoryColor = Colors.grey;
  IconData _categoryIcon = Icons.favorite;
  bool _hasCalculated = false;
  String _measurementTime = 'Morning';
  bool _afterMedication = false;
  String _bodyPosition = 'Sitting';
  
  get SharedPreferences => null;

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _pulseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateBPCategory() {
    if (_systolicController.text.isEmpty || _diastolicController.text.isEmpty) {
      return;
    }

    int systolic = int.tryParse(_systolicController.text) ?? 0;
    int diastolic = int.tryParse(_diastolicController.text) ?? 0;

    setState(() {
      _hasCalculated = true;
      if (systolic < 120 && diastolic < 80) {
        _bpCategory = 'Normal';
        _categoryColor = const Color(0xFF66BB6A);
        _categoryIcon = Icons.check_circle;
      } else if (systolic >= 120 && systolic < 130 && diastolic < 80) {
        _bpCategory = 'Elevated';
        _categoryColor = const Color(0xFFFFA726);
        _categoryIcon = Icons.trending_up;
      } else if ((systolic >= 130 && systolic < 140) || (diastolic >= 80 && diastolic < 90)) {
        _bpCategory = 'High BP (Stage 1)';
        _categoryColor = const Color(0xFFFF7043);
        _categoryIcon = Icons.warning_amber_rounded;
      } else if (systolic >= 140 || diastolic >= 90) {
        _bpCategory = 'High BP (Stage 2)';
        _categoryColor = const Color(0xFFEF5350);
        _categoryIcon = Icons.error;
      } else if (systolic >= 180 || diastolic >= 120) {
        _bpCategory = 'Hypertensive Crisis';
        _categoryColor = Colors.teal.shade900;
        _categoryIcon = Icons.emergency;
      }
    });
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      // Save locally first
      final prefs = await SharedPreferences.getInstance();
      List<String> history = prefs.getStringList('bp_history') ?? [];
      
      final entry = {
        'systolic': int.parse(_systolicController.text),
        'diastolic': int.parse(_diastolicController.text),
        'pulse': _pulseController.text.isNotEmpty ? int.parse(_pulseController.text) : null,
        'category': _bpCategory,
        'timestamp': DateTime.now().toIso8601String(),
        'time_of_day': _measurementTime,
        'after_medication': _afterMedication,
        'body_position': _bodyPosition,
        'notes': _notesController.text,
      };
      
      history.add(json.encode(entry));
      await prefs.setStringList('bp_history', history);

      // Then sync to backend (commented out for demo)
      /*
      final response = await http.post(
        Uri.parse('https://your-backend-api.com/api/bp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': 'c4661f5c-fe06-4b92-aa38-500a8ec60bf9',
          ...entry,
        }),
      );
      */

      _showSuccessDialog();
      _clearForm();
    } catch (e) {
      _showErrorSnackbar('Error: ${e.toString()}');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _clearForm() {
    _systolicController.clear();
    _diastolicController.clear();
    _pulseController.clear();
    _notesController.clear();
    setState(() {
      _hasCalculated = false;
      _bpCategory = null;
      _afterMedication = false;
      _measurementTime = 'Morning';
      _bodyPosition = 'Sitting';
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
            ),
            const SizedBox(height: 16),
            const Text('Data Saved!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Your blood pressure data has been recorded successfully.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
        actionsAlignment: MainAxisAlignment.center,
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildQuickStatsCard(),
                      const SizedBox(height: 20),
                      _buildInputCard(),
                      const SizedBox(height: 20),
                      _buildAdditionalInfoCard(),
                      const SizedBox(height: 20),
                      _buildNotesCard(),
                      const SizedBox(height: 20),
                      _buildCategoriesCard(),
                      const SizedBox(height: 20),
                      _buildSaveButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade700, Colors.teal.shade400],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.shade700.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.favorite, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Blood Pressure Monitor',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                'Track your health daily',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade50, Colors.teal.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildStatItem(Icons.calendar_today, 'This Week', '7 entries'),
          const VerticalDivider(),
          _buildStatItem(Icons.trending_down, 'Avg BP', '118/76'),
          const VerticalDivider(),
          _buildStatItem(Icons.favorite, 'Pulse', '72 bpm'),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.teal.shade700, size: 24),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Blood Pressure Reading',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _systolicController,
                  label: 'Systolic',
                  hint: '120',
                  icon: Icons.arrow_upward_rounded,
                  color: const Color(0xFFEF5350),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputField(
                  controller: _diastolicController,
                  label: 'Diastolic',
                  hint: '80',
                  icon: Icons.arrow_downward_rounded,
                  color: const Color(0xFF42A5F5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputField(
                  controller: _pulseController,
                  label: 'Pulse (BPM)',
                  hint: '72',
                  icon: Icons.favorite,
                  color: Colors.teal.shade700,
                  required: false,
                ),
              ),
            ],
          ),
          if (_hasCalculated && _bpCategory != null) ...[
            const SizedBox(height: 20),
            _buildCategoryBadge(),
          ],
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color color,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => _calculateBPCategory(),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: color.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color, width: 2),
            ),
          ),
          validator: required ? (value) {
            if (value == null || value.isEmpty) return 'Required';
            return null;
          } : null,
        ),
      ],
    );
  }

  Widget _buildCategoryBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_categoryColor.withOpacity(0.15), _categoryColor.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _categoryColor, width: 2),
      ),
      child: Row(
        children: [
          Icon(_categoryIcon, color: _categoryColor, size: 32),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your Status', style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text(
                _bpCategory!,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _categoryColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Additional Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildDropdown('Time of Day', _measurementTime, ['Morning', 'Afternoon', 'Evening', 'Night'],
              (val) => setState(() => _measurementTime = val!)),
          const SizedBox(height: 12),
          _buildDropdown('Body Position', _bodyPosition, ['Sitting', 'Standing', 'Lying Down'],
              (val) => setState(() => _bodyPosition = val!)),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('After Medication'),
            value: _afterMedication,
            onChanged: (val) => setState(() => _afterMedication = val),
            activeColor: Colors.teal.shade700,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Notes (Optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Add any notes about this reading...',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('BP Categories Reference', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildCategoryItem('Normal', '< 120/80', const Color(0xFF66BB6A), Icons.check_circle),
          _buildCategoryItem('Elevated', '120-129/< 80', const Color(0xFFFFA726), Icons.trending_up),
          _buildCategoryItem('Stage 1', '130-139/80-89', const Color(0xFFFF7043), Icons.warning_amber_rounded),
          _buildCategoryItem('Stage 2', '≥ 140/90', const Color(0xFFEF5350), Icons.error),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String name, String range, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(range, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveData,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal.shade700,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 5,
        ),
        child: _isSaving
            ? const CircularProgressIndicator(color: Colors.white)
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save_rounded, size: 24),
                  SizedBox(width: 12),
                  Text('Save Reading', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
      ),
    );
  }
}

// History Screen with Timeline
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  String _filterPeriod = 'All Time';
  
  get SharedPreferences => null;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyStrings = prefs.getStringList('bp_history') ?? [];
    setState(() {
      _history = historyStrings
          .map((str) => json.decode(str) as Map<String, dynamic>)
          .toList()
          .reversed
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterChips(),
            Expanded(
              child: _history.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _history.length,
                      itemBuilder: (context, index) => _buildHistoryItem(_history[index], index),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF00897B), Color(0xFF4DB6AC)]),
      ),
      child: Row(
        children: [
          const Icon(Icons.history, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          const Text(
            'Reading History',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: _exportData,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        children: ['All Time', 'Today', 'This Week', 'This Month'].map((filter) {
          return ChoiceChip(
            label: Text(filter),
            selected: _filterPeriod == filter,
            onSelected: (selected) => setState(() => _filterPeriod = filter),
            selectedColor: Colors.teal.shade700,
            labelStyle: TextStyle(
              color: _filterPeriod == filter ? Colors.white : Colors.black,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> entry, int index) {
    final timestamp = DateTime.parse(entry['timestamp']);
    final systolic = entry['systolic'];
    final diastolic = entry['diastolic'];
    final category = entry['category'] ?? 'Unknown';
    
    Color categoryColor = const Color(0xFF66BB6A);
    if (category.contains('Stage 2')) categoryColor = const Color(0xFFEF5350);
    else if (category.contains('Stage 1')) categoryColor = const Color(0xFFFF7043);
    else if (category.contains('Elevated')) categoryColor = const Color(0xFFFFA726);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: categoryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.favorite, color: categoryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$systolic/$diastolic mmHg',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  category,
                  style: TextStyle(fontSize: 12, color: categoryColor, fontWeight: FontWeight.w600),
                ),
                Text(
                  DateFormat('MMM dd, yyyy • hh:mm a').format(timestamp),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showEntryOptions(entry, index),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No readings yet',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your blood pressure',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  void _showEntryOptions(Map<String, dynamic> entry, int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.edit, color: Colors.teal.shade700),
              title: const Text('Edit Entry'),
              onTap: () {
                Navigator.pop(context);
                // Implement edit functionality
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Entry'),
              onTap: () async {
                Navigator.pop(context);
                await _deleteEntry(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEntry(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final historyStrings = prefs.getStringList('bp_history') ?? [];
    historyStrings.removeAt(historyStrings.length - 1 - index);
    await prefs.setStringList('bp_history', historyStrings);
    _loadHistory();
  }

  void _exportData() {
    // Implement CSV export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export feature coming soon!')),
    );
  }
}

// Insights Screen with Charts
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({Key? key}) : super(key: key);

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  String _chartPeriod = '7 Days';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildPeriodSelector(),
                    const SizedBox(height: 20),
                    _buildTrendChart(),
                    const SizedBox(height: 20),
                    _buildStatsGrid(),
                    const SizedBox(height: 20),
                    _buildInsightsCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF00897B), Color(0xFF4DB6AC)]),
      ),
      child: const Row(
        children: [
          Icon(Icons.analytics, color: Colors.white, size: 28),
          SizedBox(width: 12),
          Text(
            'Insights & Analytics',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Wrap(
      spacing: 8,
      children: ['7 Days', '30 Days', '3 Months', '1 Year'].map((period) {
        return ChoiceChip(
          label: Text(period),
          selected: _chartPeriod == period,
          onSelected: (selected) => setState(() => _chartPeriod = period),
          selectedColor: Colors.teal.shade700,
          labelStyle: TextStyle(color: _chartPeriod == period ? Colors.white : Colors.black),
        );
      }).toList(),
    );
  }

  Widget _buildTrendChart() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('BP Trend', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Text(
                'Chart visualization would go here\n(requires fl_chart package)',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        _buildStatCard('Average BP', '118/76', 'mmHg', Colors.teal.shade600, Icons.trending_down),
        _buildStatCard('Avg Pulse', '72', 'bpm', Colors.teal.shade700, Icons.favorite),
        _buildStatCard('Total Readings', '24', 'entries', Colors.teal.shade400, Icons.bar_chart),
        _buildStatCard('Normal Days', '18', 'days', Colors.green, Icons.check_circle),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, String unit, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const Spacer(),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(unit, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.teal.shade50, Colors.teal.shade100]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.teal.shade700),
              const SizedBox(width: 8),
              const Text('AI Insights', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          _buildInsightItem('✓', 'Your BP has been stable this week'),
          _buildInsightItem('⚠️', 'Evening readings tend to be higher'),
          _buildInsightItem('💡', 'Try measuring at consistent times'),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

// Settings Screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _reminders = false;
  String _reminderTime = '08:00 AM';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildSection('Profile', [
                    _buildSettingItem(Icons.person, 'Name', 'John Doe'),
                    _buildSettingItem(Icons.cake, 'Age', '45 years'),
                    _buildSettingItem(Icons.medical_information, 'Conditions', 'Hypertension'),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Notifications', [
                    SwitchListTile(
                      title: const Text('Push Notifications'),
                      value: _notifications,
                      onChanged: (val) => setState(() => _notifications = val),
                      activeColor: Colors.teal.shade700,
                    ),
                    SwitchListTile(
                      title: const Text('Daily Reminders'),
                      subtitle: Text('Remind at $_reminderTime'),
                      value: _reminders,
                      onChanged: (val) => setState(() => _reminders = val),
                      activeColor: Colors.teal.shade700,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Data', [
                    _buildSettingItem(Icons.download, 'Export Data', 'CSV format'),
                    _buildSettingItem(Icons.delete_forever, 'Clear History', 'Delete all readings'),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('About', [
                    _buildSettingItem(Icons.info, 'Version', '1.0.0'),
                    _buildSettingItem(Icons.privacy_tip, 'Privacy Policy', ''),
                    _buildSettingItem(Icons.description, 'Terms of Service', ''),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF00897B), Color(0xFF4DB6AC)]),
      ),
      child: const Row(
        children: [
          Icon(Icons.settings, color: Colors.white, size: 28),
          SizedBox(width: 12),
          Text(
            'Settings',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal.shade700),
      title: Text(title),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: () {},
    );
  }
}