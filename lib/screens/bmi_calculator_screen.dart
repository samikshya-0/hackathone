
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'dart:math';

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({Key? key}) : super(key: key);

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _ageController = TextEditingController();

  String _selectedGender = 'Male';

  double? _bmiValue;
  double? _bodyFatPercent;
  String? _bmiCategory;
  String? _bodyFatCategory;
  Color _bmiColor = Colors.grey;
  String? _healthAdvice;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _calculateBMI() {
    if (!_formKey.currentState!.validate()) return;

    final double height = double.parse(_heightController.text) / 100;
    final double weight = double.parse(_weightController.text);
    final int age = int.parse(_ageController.text);
    final bool isMale = _selectedGender == 'Male';

    // Standard BMI
    final double bmi = weight / (height * height);

    // Deurenberg body fat % formula (gender-specific math)
    // BF% = (1.20 × BMI) + (0.23 × Age) − (10.8 × sex) − 5.4
    // sex = 1 for male, 0 for female
    final double sexFactor = isMale ? 1.0 : 0.0;
    final double bf = (1.20 * bmi) + (0.23 * age) - (10.8 * sexFactor) - 5.4;

    setState(() {
      _bmiValue = bmi;
      _bodyFatPercent = bf.clamp(3.0, 65.0);
      _categorizeBMI(bmi);
      _categorizeBodyFat(bf, isMale);
    });

    _animationController.reset();
    _animationController.forward();
  }

  void _categorizeBMI(double bmi) {
    if (_selectedGender == 'Male') {
      _categorizeBMIMale(bmi);
    } else {
      _categorizeBMIFemale(bmi);
    }
  }

  void _categorizeBMIMale(double bmi) {
    if (bmi < 18.5) {
      _bmiCategory = 'Underweight';
      _bmiColor = Colors.blue;
      _healthAdvice =
          'You may need to gain weight. Include more protein and calorie-dense foods in your diet.';
    } else if (bmi < 25) {
      _bmiCategory = 'Normal Weight';
      _bmiColor = Colors.green;
      _healthAdvice =
          'Great! Maintain your lifestyle with strength training and a balanced diet.';
    } else if (bmi < 27.5) {
      _bmiCategory = 'Overweight';
      _bmiColor = Colors.orange;
      _healthAdvice =
          'Slightly above ideal range. Increase cardio and watch caloric intake.';
    } else if (bmi < 30) {
      _bmiCategory = 'Pre-Obese';
      _bmiColor = Colors.deepOrange;
      _healthAdvice =
          'Risk of metabolic issues. Consider a structured exercise and diet plan.';
    } else {
      _bmiCategory = 'Obese';
      _bmiColor = Colors.red;
      _healthAdvice =
          'Consult a healthcare provider for a personalized weight management plan.';
    }
  }

  void _categorizeBMIFemale(double bmi) {
    if (bmi < 18.0) {
      _bmiCategory = 'Underweight';
      _bmiColor = Colors.blue;
      _healthAdvice =
          'You may need to gain weight. Ensure adequate iron, calcium and calorie intake.';
    } else if (bmi < 24) {
      _bmiCategory = 'Normal Weight';
      _bmiColor = Colors.green;
      _healthAdvice =
          'Great! Maintain a balanced diet rich in vitamins and regular physical activity.';
    } else if (bmi < 27) {
      _bmiCategory = 'Overweight';
      _bmiColor = Colors.orange;
      _healthAdvice =
          'Slightly above ideal range. Focus on balanced nutrition and regular exercise.';
    } else if (bmi < 30) {
      _bmiCategory = 'Pre-Obese';
      _bmiColor = Colors.deepOrange;
      _healthAdvice =
          'Increased health risk. Consider consulting a dietitian for a structured plan.';
    } else {
      _bmiCategory = 'Obese';
      _bmiColor = Colors.red;
      _healthAdvice =
          'Consult a healthcare provider for a personalized weight management plan.';
    }
  }

  // Gender-specific body fat % ranges (ACE classification)
  void _categorizeBodyFat(double bf, bool isMale) {
    if (isMale) {
      if (bf < 6) {
        _bodyFatCategory = 'Essential Fat';
      } else if (bf < 14) {
        _bodyFatCategory = 'Athletic';
      } else if (bf < 18) {
        _bodyFatCategory = 'Fitness';
      } else if (bf < 25) {
        _bodyFatCategory = 'Average';
      } else {
        _bodyFatCategory = 'High Body Fat';
      }
    } else {
      if (bf < 14) {
        _bodyFatCategory = 'Essential Fat';
      } else if (bf < 21) {
        _bodyFatCategory = 'Athletic';
      } else if (bf < 25) {
        _bodyFatCategory = 'Fitness';
      } else if (bf < 32) {
        _bodyFatCategory = 'Average';
      } else {
        _bodyFatCategory = 'High Body Fat';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          color: Colors.teal.shade700,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'BMI Calculator',
          style: TextStyle(
            color: Colors.teal.shade700,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.teal.shade400, Colors.cyan.shade400],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.calculate,
                      size: 48,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Body Mass Index',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Calculate your BMI to understand your body composition',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Gender Selection
              _buildGenderSelector(),
              const SizedBox(height: 24),

              // Age Input
              _buildInputCard(
                controller: _ageController,
                label: 'Age',
                hint: 'Enter your age',
                unit: 'yrs',
                icon: Icons.cake_outlined,
                color: Colors.teal,
                minValue: 15,
                maxValue: 100,
                isInteger: true,
              ),
              const SizedBox(height: 16),

              // Height Input
              _buildInputCard(
                controller: _heightController,
                label: 'Height',
                hint: 'Enter your height',
                unit: 'cm',
                icon: Icons.height,
                color: Colors.purple,
                minValue: 100,
                maxValue: 250,
              ),
              const SizedBox(height: 16),

              // Weight Input
              _buildInputCard(
                controller: _weightController,
                label: 'Weight',
                hint: 'Enter your weight',
                unit: 'kg',
                icon: Icons.monitor_weight,
                color: Colors.indigo,
                minValue: 30,
                maxValue: 300,
              ),
              const SizedBox(height: 32),

              // Calculate Button
              ElevatedButton(
                onPressed: _calculateBMI,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calculate, size: 24, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Calculate BMI',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // BMI Result (Compact Version)
              if (_bmiValue != null) ...[
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(16), // smaller padding
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _bmiColor.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Your BMI',
                          style: TextStyle(
                            fontSize: 14, // smaller font
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _bmiValue!.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 48, // smaller font
                            fontWeight: FontWeight.bold,
                            color: _bmiColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _bmiColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _bmiCategory!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _bmiColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Body Fat % result
                        if (_bodyFatPercent != null) ...[                          
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.teal.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.teal.shade200),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Estimated Body Fat',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.teal.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_bodyFatPercent!.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _bodyFatCategory ?? '',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.teal.shade800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Deurenberg formula · ${_selectedGender}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.teal.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline,
                                  color: _bmiColor, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _healthAdvice!,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // BMI Scale Chart
              _buildBMIScale(),
              const SizedBox(height: 32),

              // Continue Button
              if (_bmiValue != null)
                OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/dashboard');
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.teal.shade600, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'View Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String unit,
    required IconData icon,
    required Color color,
    required double minValue,
    required double maxValue,
    bool isInteger = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !isInteger),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            isInteger ? RegExp(r'^\d+') : RegExp(r'^\d+\.?\d{0,2}'),
          ),
        ],
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          suffixText: unit,
          suffixStyle: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your $label';
          }
          double? val = double.tryParse(value);
          if (val == null) {
            return 'Enter a valid number';
          }
          if (val < minValue || val > maxValue) {
            return 'Value should be between $minValue-$maxValue';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildGenderOption(
            label: 'Male',
            icon: Icons.male,
            isSelected: _selectedGender == 'Male',
          ),
          const SizedBox(width: 6),
          _buildGenderOption(
            label: 'Female',
            icon: Icons.female,
            isSelected: _selectedGender == 'Female',
          ),
        ],
      ),
    );
  }

  Widget _buildGenderOption({
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedGender = label;
            // Recalculate if a result already exists
            if (_bmiValue != null) {
              _categorizeBMI(_bmiValue!);
              // Recalculate body fat with new gender
              if (_ageController.text.isNotEmpty) {
                final bool isMale = _selectedGender == 'Male';
                final double sexFactor = isMale ? 1.0 : 0.0;
                final int age = int.parse(_ageController.text);
                final double bf =
                    (1.20 * _bmiValue!) + (0.23 * age) - (10.8 * sexFactor) - 5.4;
                _bodyFatPercent = bf.clamp(3.0, 65.0);
                _categorizeBodyFat(bf, isMale);
              }
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.teal.shade600
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? Colors.white : Colors.grey.shade500,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBMIScale() {
    final bool isMale = _selectedGender == 'Male';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'BMI Categories',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _selectedGender,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.teal.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isMale) ...[
            _buildScaleItem('< 18.5', 'Underweight', Colors.blue),
            _buildScaleItem('18.5 - 24.9', 'Normal Weight', Colors.green),
            _buildScaleItem('25.0 - 27.4', 'Overweight', Colors.orange),
            _buildScaleItem('27.5 - 29.9', 'Pre-Obese', Colors.deepOrange),
            _buildScaleItem('≥ 30.0', 'Obese', Colors.red),
          ] else ...[
            _buildScaleItem('< 18.0', 'Underweight', Colors.blue),
            _buildScaleItem('18.0 - 23.9', 'Normal Weight', Colors.green),
            _buildScaleItem('24.0 - 26.9', 'Overweight', Colors.orange),
            _buildScaleItem('27.0 - 29.9', 'Pre-Obese', Colors.deepOrange),
            _buildScaleItem('≥ 30.0', 'Obese', Colors.red),
          ],
        ],
      ),
    );
  }

  Widget _buildScaleItem(String range, String label, Color color) {
    bool isActive = _bmiCategory == label;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? color : Colors.grey.shade300,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? color : Colors.black87,
              ),
            ),
          ),
          Text(
            range,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
