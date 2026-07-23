import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:grammar_qa_app/features/questions/data/models/question_models.dart';
import 'package:grammar_qa_app/features/questions/domain/entities/question_entity.dart';

class AddQuestionsScreen extends StatefulWidget {
  const AddQuestionsScreen({super.key});

  @override
  State<AddQuestionsScreen> createState() => _AddQuestionsScreenState();
}

class _AddQuestionsScreenState extends State<AddQuestionsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  int _correctAnswerIndex = 0;
  String _category = 'عام';
  String _difficulty = 'easy';
  bool _isLoading = false;

  // ✅ استخدم GetIt بدل FirebaseFirestore.instance المباشر
  final FirebaseFirestore _firestore = GetIt.I<FirebaseFirestore>();

  final List<String> _categories = ['عام', 'نحو', 'صرف', 'بلاغة', 'إملاء'];
  final List<Map<String, dynamic>> _difficulties = [
    {'label': 'سهل', 'value': 'easy'},
    {'label': 'متوسط', 'value': 'medium'},
    {'label': 'صعب', 'value': 'hard'},
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'إضافة أسئلة',
        style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
      ),
      centerTitle: true,
      backgroundColor: const Color(0xFF2E7D32),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'أضف سؤال جديد',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ✅ السؤال
                  _buildTextField(
                    controller: _questionController,
                    label: 'السؤال',
                    hint: 'اكتب السؤال هنا...',
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'الرجاء كتابة السؤال';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ✅ الخيارات
                  const Text(
                    'الخيارات:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (int i = 0; i < 4; i++) ...[
                    Row(
                      children: [
                        Radio<int>(
                          value: i,
                          groupValue: _correctAnswerIndex,
                          onChanged: (value) {
                            setState(() => _correctAnswerIndex = value!);
                          },
                          activeColor: const Color(0xFF2E7D32),
                        ),
                        Expanded(
                          child: _buildTextField(
                            controller: _optionControllers[i],
                            label: 'الخيار ${i + 1}',
                            hint: 'اكتب الخيار ${i + 1}...',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'الرجاء كتابة الخيار';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  // ✅ التصنيف
                  const Text(
                    'التصنيف:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    dropdownColor: const Color(0xFF16213E),
                    style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                    decoration: _buildInputDecoration('اختر التصنيف'),
                    items: _categories
                        .map(
                          (category) => DropdownMenuItem<String>(
                            value: category,
                            child: Text(category, style: const TextStyle(color: Colors.white)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _category = value!);
                    },
                  ),
                  const SizedBox(height: 16),

                  // ✅ الصعوبة
                  const Text(
                    'الصعوبة:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _difficulty,
                    dropdownColor: const Color(0xFF16213E),
                    style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                    decoration: _buildInputDecoration('اختر الصعوبة'),
                    items: _difficulties
                        .map(
                          (diff) => DropdownMenuItem<String>(
                            value: diff['value'] as String,
                            child: Text(diff['label'] as String, style: const TextStyle(color: Colors.white)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _difficulty = value!);
                    },
                  ),
                  const SizedBox(height: 24),

                  // ✅ زر الإضافة
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _addQuestion,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.add, color: Colors.white, size: 28),
                    label: Text(
                      _isLoading ? 'جاري الإضافة...' : 'إضافة السؤال',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void dispose() {
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final options = _optionControllers.map((c) => c.text.trim()).toList();

      // ✅ FIXED: Use correct parameter names and types
      final question = QuestionModel(
        id: '', // Will be generated by Firestore
        questionText: _questionController.text.trim(),
        type: QuestionType.multipleChoice,
        difficulty: _parseDifficulty(_difficulty),
        category: _category,
        options: options,
        correctAnswerIndex: _correctAnswerIndex,
        createdAt: DateTime.now(),
      );

      // ✅ FIXED: Use toFirestore() instead of toMap()
      await _firestore.collection('questions').add(question.toFirestore());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إضافة السؤال بنجاح!', style: TextStyle(fontFamily: 'Cairo', fontSize: 16)),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
        _clearForm();
      }
      // ✅ FIXED: Specify exception type
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ: $e', style: const TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _buildInputDecoration(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
    hintStyle: const TextStyle(color: Colors.white38, fontFamily: 'Cairo'),
    filled: true,
    fillColor: const Color(0xFF0F3460),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF2E7D32)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.white24),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
    ),
    errorStyle: const TextStyle(color: Colors.redAccent, fontFamily: 'Cairo'),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    validator: validator,
    style: const TextStyle(color: Colors.white, fontFamily: 'Cairo', fontSize: 16),
    decoration: _buildInputDecoration(label, hint: hint),
  );

  void _clearForm() {
    _questionController.clear();
    for (final controller in _optionControllers) {
      controller.clear();
    }
    setState(() {
      _correctAnswerIndex = 0;
      _category = 'عام';
      _difficulty = 'easy';
    });
  }

  /// ✅ Helper: Convert string difficulty to DifficultyLevel enum
  DifficultyLevel _parseDifficulty(String value) =>
      DifficultyLevel.values.firstWhere((e) => e.name == value, orElse: () => DifficultyLevel.easy);
}
