import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grammar_qa_app/features/questions/data/models/question_models.dart'; // ✅ الموديل الموحد
import 'package:grammar_qa_app/features/questions/domain/entities/question_entity.dart'; // ✅ Enums: QuestionType, DifficultyLevel
import 'package:grammar_qa_app/features/quiz/presentation/widgets/quiz_options_section.dart';
import 'package:grammar_qa_app/features/quiz/presentation/widgets/quiz_question_section.dart';
import 'package:grammar_qa_app/features/quiz/presentation/widgets/quiz_timer_section.dart';
import 'package:just_audio/just_audio.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({required this.level, required this.grade, super.key});
  final String level;
  final int grade;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // --- State Variables ---
  List<QuestionModel> _questions = []; // ✅ List<QuestionModel>
  int _currentQuestion = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool _quizFinished = false;
  bool _isLoading = true;

  // Track all user answers: {questionIndex: selectedAnswerIndex}
  final Map<int, int> _userSelectedAnswers = {};

  // --- Timer ---
  Timer? _timer;
  int _timeLeft = 30;

  // --- Audio ---
  final AudioPlayer _audioPlayer = AudioPlayer();

  // ═══════════════════════════════════════════════════════════════
  //  BUILD METHODS
  // ═══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Color(0xFFD4AF37)))),
      );
    }

    if (_quizFinished) {
      return _buildResultScreen();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        _showExitConfirmation();
      },
      child: Scaffold(appBar: _buildAppBar(), body: _buildQuizBody()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_initQuiz());
  }

  // --- AppBar ---
  PreferredSizeWidget _buildAppBar() => AppBar(
    title: Text('${widget.level} - المرحلة ${widget.grade}', style: const TextStyle(fontFamily: 'Cairo')),
    backgroundColor: const Color(0xFF1A1A2E),
    foregroundColor: Colors.white,
    actions: [
      QuizTimer(remainingSeconds: _timeLeft, isLow: _timeLeft < 10),
      TextButton(
        onPressed: _showFinishConfirmation,
        child: const Text(
          'إنهاء',
          style: TextStyle(color: Colors.white, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );

  // --- Explanation ---
  Widget _buildExplanation(QuestionModel currentQ) {
    final isCorrect = _selectedAnswer == currentQ.correctAnswerIndex;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCorrect ? Colors.green : Colors.red),
      ),
      child: Text(
        currentQ.explanation ?? '',
        style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
        textAlign: TextAlign.center,
      ),
    );
  }

  // --- Quiz Body ---
  Widget _buildQuizBody() {
    final currentQ = _questions[_currentQuestion]; // ✅ QuestionModel

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A0A1A), Color(0xFF1A1A2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress
            LinearProgressIndicator(
              value: (_currentQuestion + 1) / _questions.length,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFD4AF37)),
            ),
            const SizedBox(height: 8),
            Text(
              'السؤال ${_currentQuestion + 1} من ${_questions.length}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontFamily: 'Cairo'),
            ),
            const SizedBox(height: 24),

            // Question Card ✅ QuestionModel
            QuizQuestion(question: currentQ),
            const SizedBox(height: 24),

            // Answer Buttons ✅ QuestionModel
            QuizOptions(
              question: currentQ,
              selectedAnswer: _selectedAnswer,
              answered: _answered,
              onOptionSelected: _checkAnswer,
            ),

            // Explanation
            if (_answered) _buildExplanation(currentQ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  RESULT SCREEN
  // ═══════════════════════════════════════════════════════════════

  Widget _buildResultScreen() {
    final percentage = (_score / (_questions.length * 10)) * 100;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0A1A), Color(0xFF1A1A2E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(percentage >= 60 ? Icons.emoji_events : Icons.school, size: 80, color: const Color(0xFFD4AF37)),
                  const SizedBox(height: 24),
                  Text(
                    'النتيجة',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withValues(alpha: 0.9),
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$_score / ${_questions.length * 10}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD4AF37),
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 24,
                      color: percentage >= 60 ? Colors.green : Colors.orange,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildReviewSection(),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.home),
                    label: const Text('العودة للرئيسية', style: TextStyle(fontFamily: 'Cairo')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReviewSection() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)),
    child: Column(
      children: [
        const Text(
          'مراجعة الإجابات',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Cairo'),
        ),
        const SizedBox(height: 16),
        ...List.generate(_questions.length, (index) {
          final userAnswer = _userSelectedAnswers[index];
          final correctAnswer = _questions[index].correctAnswerIndex;
          final isCorrect = userAnswer == correctAnswer;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isCorrect ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isCorrect ? Colors.green : Colors.red),
            ),
            child: Row(
              children: [
                Icon(isCorrect ? Icons.check_circle : Icons.cancel, color: isCorrect ? Colors.green : Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'س ${index + 1}: ${_questions[index].questionText}',
                        style: const TextStyle(color: Colors.white, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'إجابتك: ${userAnswer != null && userAnswer != -1 ? _questions[index].options[userAnswer] : 'لم تجب'}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontFamily: 'Cairo'),
                      ),
                      Text(
                        'الصحيحة: ${_questions[index].options[correctAnswer]}',
                        style: const TextStyle(color: Colors.green, fontFamily: 'Cairo'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════
  //  ANSWER LOGIC
  // ═══════════════════════════════════════════════════════════════

  Future<void> _checkAnswer(int index) async {
    if (_answered || _quizFinished) {
      return;
    }

    _timer?.cancel();

    setState(() {
      _selectedAnswer = index;
      _userSelectedAnswers[_currentQuestion] = index;
      _answered = true;
      if (index == _questions[_currentQuestion].correctAnswerIndex) {
        _score += 10;
        unawaited(_playSuccessSound());
      } else {
        unawaited(_playErrorSound());
      }
    });

    unawaited(
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _nextQuestion();
        }
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  QUIZ FINISH & RESULTS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _finishQuiz() async {
    setState(() => _quizFinished = true);
    _timer?.cancel();
    await _saveResults();
  }

  // ═══════════════════════════════════════════════════════════════
  //  LOCAL QUESTIONS BANK (30 Questions) → List<QuestionModel>
  // ═══════════════════════════════════════════════════════════════

  List<QuestionModel> _getAllQuestions() => [
    QuestionModel(
      id: 'q1',
      questionText: 'الأسماء الخمسة تُجر بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الألف', 'الياء'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'الأسماء الخمسة: أب، أخ، حم، فم، ذو. تُجر بالياء: أبيكَ، أخيكَ',
    ),
    QuestionModel(
      id: 'q2',
      questionText: 'الأسماء الخمسة تُنصب بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الواو', 'الألف', 'الكسرة'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'الأسماء الخمسة تُنصب بالألف: أباكَ، أخاكَ',
    ),
    QuestionModel(
      id: 'q3',
      questionText: 'الأسماء الخمسة تُرفع بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الواو', 'الكسرة'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'الأسماء الخمسة تُرفع بالواو: أبوكَ، أخوكَ',
    ),
    QuestionModel(
      id: 'q4',
      questionText: 'المفعول المطلق يُستعمل للـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['تَوكيد المعنى', 'الشرط', 'الاستفهام'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'المفعول المطلق يُستعمل لتوكيد المعنى: ضربته ضرباُ',
    ),
    QuestionModel(
      id: 'q5',
      questionText: 'حروف الجرّ هي:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['في، من، إلى، عن، على', 'قد، لعلّ، ربّ', 'لم، لن، لا'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'حروف الجرّ: من، إلى، عن، على، في، الباء، الكاف، اللام',
    ),
    QuestionModel(
      id: 'q6',
      questionText: 'الفعل الماضي يُبنى على:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفتح', 'الضم', 'الكسرة'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'الفعل الماضي يُبنى على الفتح: كتبَ، درسَ',
    ),
    QuestionModel(
      id: 'q7',
      questionText: 'الفعل المضارع يُبنى على:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفتح', 'الضم', 'السكون'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'الفعل المضارع يُبنى على الضم: يكتبُ، يدرسُ',
    ),
    QuestionModel(
      id: 'q8',
      questionText: 'الفعل الأمر يُبنى على:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفتح', 'الضم', 'السكون'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'الفعل الأمر يُبنى على السكون: اكتبْ، ادرسْ',
    ),
    QuestionModel(
      id: 'q9',
      questionText: 'المبتدأ يُرفع بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الفتحة', 'الكسرة'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'المبتدأ مرفوع وعلامة رفعه الضمة: الطالبُ مجتهدٌ',
    ),
    QuestionModel(
      id: 'q10',
      questionText: 'الخبر يُرفع بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الفتحة', 'الكسرة'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'الخبر مرفوع وعلامة رفعه الضمة: الطالبُ مجتهدٌ',
    ),
    QuestionModel(
      id: 'q11',
      questionText: 'المفعول به يُنصب بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الفتحة', 'الكسرة'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'المفعول به منصوب وعلامة نصبه الفتحة: كتبَ الطالبُ الدرسَ',
    ),
    QuestionModel(
      id: 'q12',
      questionText: 'حروف المدّ هي:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الألف، الواو، الياء', 'الهمزة، الألف', 'السكون، الشدة'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'حروف المدّ: الألف، الواو، الياء: قالَ، قولٌ، قيلَ',
    ),
    QuestionModel(
      id: 'q13',
      questionText: 'الضمائر المنفصلة هي:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['أنا، نحن، أنتَ', 'هو، هي، هم', 'كل ما سبق'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'الضمائر المنفصلة: أنا، نحن، أنتَ، أنتِ، هو، هي، هم، هنّ',
    ),
    QuestionModel(
      id: 'q14',
      questionText: 'الإضافة تُستخدم لـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الملكية', 'التخصيص', 'التوكيد'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'الإضافة تُستخدم للملكية: كتابُ الطالبِ',
    ),
    QuestionModel(
      id: 'q15',
      questionText: 'العدد المركب هو:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['من 3 إلى 10', 'من 11 إلى 99', 'من 100 فما فوق'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'العدد المركب: من 11 إلى 99 مثل: اثنا عشر، ثلاثة وعشرون',
    ),
    QuestionModel(
      id: 'q16',
      questionText: 'كان وأخواتها تُرفع:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['المبتدأ', 'الخبر', 'المفعول به'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'كان وأخواتها ترفع المبتدأ (اسمها) وتنصب الخبر (خبرها)',
    ),
    QuestionModel(
      id: 'q17',
      questionText: 'إنّ وأخواتها تُنصب:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['المبتدأ', 'الخبر', 'المفعول به'],
      correctAnswerIndex: 0,
      createdAt: DateTime.now(),
      explanation: 'إنّ وأخواتها تنصب المبتدأ (اسمها) وترفع الخبر (خبرها)',
    ),
    QuestionModel(
      id: 'q18',
      questionText: 'النعت يتبع المنعوت في:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الإعراب فقط', 'التعريف والتنكير فقط', 'الإعراب والتعريف والتنكير والعدد'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'النعت يتبع المنعوت في الإعراب والتعريف والتنكير والعدد',
    ),
    QuestionModel(
      id: 'q19',
      questionText: 'الحال يُنصب بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الفتحة', 'الكسرة'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'الحال منصوب وعلامة نصبه الفتحة: جاء الطالبُ مسرعاُ',
    ),
    QuestionModel(
      id: 'q20',
      questionText: 'التمييز يُنصب بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الفتحة', 'الكسرة'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'التمييز منصوب وعلامة نصبه الفتحة: شربتُ لتراُ من الماءِ',
    ),
    QuestionModel(
      id: 'q21',
      questionText: 'المستثنى بإلاّ يُنصب بـ:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الضمة', 'الفتحة', 'الكسرة'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'المستثنى بإلاّ منصوب: جاء الطلابُ إلاّ خالداُ',
    ),
    QuestionModel(
      id: 'q22',
      questionText: 'التوكيد المعنوي يأتي بعد:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['المبتدأ', 'الفعل', 'الاسم المؤكد'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'التوكيد المعنوي يأتي بعد الاسم المؤكد: جاء الطالبُ نفسُهُ',
    ),
    QuestionModel(
      id: 'q23',
      questionText: 'بدل الكل من الكل يأتي بعد:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الكل', 'الجزء', 'الاسم المبدل منه'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'بدل الكل من الكل يأتي بعد الاسم المبدل منه: قام المعلمُ الأستاذُ',
    ),
    QuestionModel(
      id: 'q24',
      questionText: 'المعطوف يتبع المعطوف عليه في:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الإعراب فقط', 'التعريف فقط', 'الإعراب والتعريف والتنكير'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'المعطوف يتبع المعطوف عليه في الإعراب والتعريف والتنكير',
    ),
    QuestionModel(
      id: 'q25',
      questionText: 'حروف العطف هي:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الواو، الفاء، ثمّ', 'أو، أم، إما', 'كل ما سبق'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'حروف العطف: الواو، الفاء، ثمّ، أو، أم، إما، بل، لا، لكن',
    ),
    QuestionModel(
      id: 'q26',
      questionText: 'الضمير المتصل في الفعل يدل على:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفاعل', 'المفعول', 'حسب موقعه'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'الضمير المتصل في الفعل يدل على الفاعل أو المفعول حسب موقعه',
    ),
    QuestionModel(
      id: 'q27',
      questionText: 'المصدر المؤول من أنّ وأخواتها يُعمل عمل:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الاسم', 'الفعل', 'الحرف'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'المصدر المؤول من أنّ وأخواتها يعمل عمل الفعل: علمتُ أنّ الطالبَ مجتهعُ',
    ),
    QuestionModel(
      id: 'q28',
      questionText: 'الصفة المشبهة باسم الفاعل تُشتق من:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفعل الثلاثي', 'الفعل غير الثلاثي', 'كليهما'],
      correctAnswerIndex: 2,
      createdAt: DateTime.now(),
      explanation: 'الصفة المشبهة تُشتق من الفعل الثلاثي وغير الثلاثي: كاتب، قارئ',
    ),
    QuestionModel(
      id: 'q29',
      questionText: 'اسم الفاعل يُعرب إعراب:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفعل', 'الاسم', 'حسب موقعه'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'اسم الفاعل يُعرب إعراب الاسم: الكاتبُ مجتهدُ',
    ),
    QuestionModel(
      id: 'q30',
      questionText: 'اسم المفعول يُعرب إعراب:',
      type: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      category: 'grammar',
      options: const ['الفعل', 'الاسم', 'حسب موقعه'],
      correctAnswerIndex: 1,
      createdAt: DateTime.now(),
      explanation: 'اسم المفعول يُعرب إعراب الاسم: المكتوبُ واضحُ',
    ),
  ];

  void _handleTimeUp() {
    if (!_answered && !_quizFinished) {
      setState(() {
        _answered = true;
        _userSelectedAnswers[_currentQuestion] = -1;
      });
      unawaited(
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _nextQuestion();
          }
        }),
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════
  //  INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _initQuiz() async {
    await _loadQuestionsData();
    _startTimer();
  }

  void _loadLocalQuestions() {
    if (!mounted) {
      return;
    }
    setState(() {
      _questions = _getAllQuestions(); // ✅ List<QuestionModel>
      _isLoading = false;
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  DATA LAYER (Prepared for Repository migration)
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadQuestionsData() async {
    try {
      // TODO: Fetch from QuestionRepository
      // final questions = await getIt<QuestionRepository>().getQuestions(
      //   category: widget.level,
      //   difficulty: widget.grade.toString(),
      // );
      _loadLocalQuestions();
    } on Object catch (e) {
      debugPrint('Error loading questions: $e');
      _loadLocalQuestions();
    }
  }

  void _nextQuestion() {
    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
        _selectedAnswer = null;
        _answered = false;
      });
      _startTimer();
    } else {
      _finishQuiz();
    }
  }

  Future<void> _playErrorSound() async {
    try {
      await _audioPlayer.setAsset('assets/audio/error.mp3');
      await _audioPlayer.play();
    } on Object catch (e) {
      debugPrint('Error playing error sound: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  //  AUDIO
  // ═══════════════════════════════════════════════════════════════

  Future<void> _playSuccessSound() async {
    try {
      await _audioPlayer.setAsset('assets/audio/success.mp3');
      await _audioPlayer.play();
    } on Object catch (e) {
      debugPrint('Error playing success sound: $e');
    }
  }

  Future<void> _saveResults() =>
      // Result saving is not implemented yet.
      Future<void>.value();

  // ═══════════════════════════════════════════════════════════════
  //  DIALOGS
  // ═══════════════════════════════════════════════════════════════

  void _showExitConfirmation() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text(
          'تأكيد الخروج',
          style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
        ),
        content: const Text(
          'هل تريد الخروج من الاختبار؟ سيتم فقدان تقدمك.',
          style: TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('خروج', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }

  void _showFinishConfirmation() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text(
          'إنهاء الاختبار',
          style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
        ),
        content: Text(
          'هل تريد إنهاء الاختبار الآن؟\nلقد أجبت على ${_userSelectedAnswers.length} من ${_questions.length} سؤال.',
          style: const TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishQuiz();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
            child: const Text(
              'إنهاء',
              style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  TIMER LOGIC
  // ═══════════════════════════════════════════════════════════════

  void _startTimer() {
    _timeLeft = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          timer.cancel();
          _handleTimeUp();
        }
      });
    });
  }
}
