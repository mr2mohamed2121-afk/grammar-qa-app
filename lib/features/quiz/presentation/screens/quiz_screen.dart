import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizScreen extends StatefulWidget {
  final String level;
  final int grade;

  const QuizScreen({
    super.key,
    required this.level,
    required this.grade,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestion = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool _quizFinished = false;
  bool _isLoading = true;

  // Track all user answers
  Map<int, int> _userSelectedAnswers = {};

  late Timer _timer;
  int _timeLeft = 30;
  bool _timerActive = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('questions')
          .where('level', isEqualTo: widget.level)
          .where('grade', isEqualTo: widget.grade)
          .where('isActive', isEqualTo: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          _questions = snapshot.docs.map((doc) => doc.data()).toList();
          _isLoading = false;
        });
      } else {
        _loadLocalQuestions();
      }
    } catch (e) {
      _loadLocalQuestions();
    }
    _startTimer();
  }

  void _loadLocalQuestions() {
    setState(() {
      _questions = _getAllQuestions();
      _isLoading = false;
    });
  }

  // ✅ 30 Questions - All grammar questions
  List<Map<String, dynamic>> _getAllQuestions() {
    return [
      {
        'question': 'الأسماء الخمسة تُجر بـ:',
        'answers': ['الضمة', 'الألف', 'الياء'],
        'correct': 2,
        'explanation': 'الأسماء الخمسة: أب، أخ، حم، فم، ذو. تُجر بالياء: أبيكَ، أخيكَ',
      },
      {
        'question': 'الأسماء الخمسة تُنصب بـ:',
        'answers': ['الواو', 'الألف', 'الكسرة'],
        'correct': 1,
        'explanation': 'الأسماء الخمسة تُنصب بالألف: أباكَ، أخاكَ',
      },
      {
        'question': 'الأسماء الخمسة تُرفع بـ:',
        'answers': ['الضمة', 'الواو', 'الكسرة'],
        'correct': 1,
        'explanation': 'الأسماء الخمسة تُرفع بالواو: أبوكَ، أخوكَ',
      },
      {
        'question': 'المفعول المطلق يُستعمل للـ:',
        'answers': ['تَوكيد المعنى', 'الشرط', 'الاستفهام'],
        'correct': 0,
        'explanation': 'المفعول المطلق يُستعمل لتوكيد المعنى: ضربته ضرباً',
      },
      {
        'question': 'حروف الجرّ هي:',
        'answers': ['في، من، إلى، عن، على', 'قد، لعلّ، ربّ', 'لم، لن، لا'],
        'correct': 0,
        'explanation': 'حروف الجرّ: من، إلى، عن، على، في، الباء، الكاف، اللام',
      },
      {
        'question': 'الفعل الماضي يُبنى على:',
        'answers': ['الفتح', 'الضم', 'الكسرة'],
        'correct': 0,
        'explanation': 'الفعل الماضي يُبنى على الفتح: كتبَ، درسَ',
      },
      {
        'question': 'الفعل المضارع يُبنى على:',
        'answers': ['الفتح', 'الضم', 'السكون'],
        'correct': 1,
        'explanation': 'الفعل المضارع يُبنى على الضم: يكتبُ، يدرسُ',
      },
      {
        'question': 'الفعل الأمر يُبنى على:',
        'answers': ['الفتح', 'الضم', 'السكون'],
        'correct': 2,
        'explanation': 'الفعل الأمر يُبنى على السكون: اكتبْ، ادرسْ',
      },
      {
        'question': 'المبتدأ يُرفع بـ:',
        'answers': ['الضمة', 'الفتحة', 'الكسرة'],
        'correct': 0,
        'explanation': 'المبتدأ مرفوع وعلامة رفعه الضمة: الطالبُ مجتهدٌ',
      },
      {
        'question': 'الخبر يُرفع بـ:',
        'answers': ['الضمة', 'الفتحة', 'الكسرة'],
        'correct': 0,
        'explanation': 'الخبر مرفوع وعلامة رفعه الضمة: الطالبُ مجتهدٌ',
      },
      {
        'question': 'المفعول به يُنصب بـ:',
        'answers': ['الضمة', 'الفتحة', 'الكسرة'],
        'correct': 1,
        'explanation': 'المفعول به منصوب وعلامة نصبه الفتحة: كتبَ الطالبُ الدرسَ',
      },
      {
        'question': 'حروف المدّ هي:',
        'answers': ['الألف، الواو، الياء', 'الهمزة، الألف', 'السكون، الشدة'],
        'correct': 0,
        'explanation': 'حروف المدّ: الألف، الواو، الياء: قالَ، قولٌ، قيلَ',
      },
      {
        'question': 'الضمائر المنفصلة هي:',
        'answers': ['أنا، نحن، أنتَ', 'هو، هي، هم', 'كل ما سبق'],
        'correct': 2,
        'explanation': 'الضمائر المنفصلة: أنا، نحن، أنتَ، أنتِ، هو، هي، هم، هنّ',
      },
      {
        'question': 'الإضافة تُستخدم لـ:',
        'answers': ['الملكية', 'التخصيص', 'التوكيد'],
        'correct': 0,
        'explanation': 'الإضافة تُستخدم للملكية: كتابُ الطالبِ',
      },
      {
        'question': 'العدد المركب هو:',
        'answers': ['من 3 إلى 10', 'من 11 إلى 99', 'من 100 فما فوق'],
        'correct': 1,
        'explanation': 'العدد المركب: من 11 إلى 99 مثل: اثنا عشر، ثلاثة وعشرون',
      },
      {
        'question': 'كان وأخواتها تُرفع:',
        'answers': ['المبتدأ', 'الخبر', 'المفعول به'],
        'correct': 0,
        'explanation': 'كان وأخواتها ترفع المبتدأ (اسمها) وتنصب الخبر (خبرها)',
      },
      {
        'question': 'إنّ وأخواتها تُنصب:',
        'answers': ['المبتدأ', 'الخبر', 'المفعول به'],
        'correct': 0,
        'explanation': 'إنّ وأخواتها تنصب المبتدأ (اسمها) وترفع الخبر (خبرها)',
      },
      {
        'question': 'النعت يتبع المنعوت في:',
        'answers': ['الإعراب فقط', 'التعريف والتنكير فقط', 'الإعراب والتعريف والتنكير والعدد'],
        'correct': 2,
        'explanation': 'النعت يتبع المنعوت في الإعراب والتعريف والتنكير والعدد',
      },
      {
        'question': 'الحال يُنصب بـ:',
        'answers': ['الضمة', 'الفتحة', 'الكسرة'],
        'correct': 1,
        'explanation': 'الحال منصوب وعلامة نصبه الفتحة: جاء الطالبُ مسرعاً',
      },
      {
        'question': 'التمييز يُنصب بـ:',
        'answers': ['الضمة', 'الفتحة', 'الكسرة'],
        'correct': 1,
        'explanation': 'التمييز منصوب وعلامة نصبه الفتحة: شربتُ لتراً من الماءِ',
      },
      {
        'question': 'المستثنى بإلاّ يُنصب بـ:',
        'answers': ['الضمة', 'الفتحة', 'الكسرة'],
        'correct': 1,
        'explanation': 'المستثنى بإلاّ منصوب: جاء الطلابُ إلاّ خالداً',
      },
      {
        'question': 'التوكيد المعنوي يأتي بعد:',
        'answers': ['المبتدأ', 'الفعل', 'الاسم المؤكد'],
        'correct': 2,
        'explanation': 'التوكيد المعنوي يأتي بعد الاسم المؤكد: جاء الطالبُ نفسُهُ',
      },
      {
        'question': 'بدل الكل من الكل يأتي بعد:',
        'answers': ['الكل', 'الجزء', 'الاسم المبدل منه'],
        'correct': 2,
        'explanation': 'بدل الكل من الكل يأتي بعد الاسم المبدل منه: قام المعلمُ الأستاذُ',
      },
      {
        'question': 'المعطوف يتبع المعطوف عليه في:',
        'answers': ['الإعراب فقط', 'التعريف فقط', 'الإعراب والتعريف والتنكير'],
        'correct': 2,
        'explanation': 'المعطوف يتبع المعطوف عليه في الإعراب والتعريف والتنكير',
      },
      {
        'question': 'حروف العطف هي:',
        'answers': ['الواو، الفاء، ثمّ', 'أو، أم، إما', 'كل ما سبق'],
        'correct': 2,
        'explanation': 'حروف العطف: الواو، الفاء، ثمّ، أو، أم، إما، بل، لا، لكن',
      },
      {
        'question': 'الضمير المتصل في الفعل يدل على:',
        'answers': ['الفاعل', 'المفعول', 'حسب موقعه'],
        'correct': 2,
        'explanation': 'الضمير المتصل في الفعل يدل على الفاعل أو المفعول حسب موقعه',
      },
      {
        'question': 'المصدر المؤول من أنّ وأخواتها يُعمل عمل:',
        'answers': ['الاسم', 'الفعل', 'الحرف'],
        'correct': 1,
        'explanation': 'المصدر المؤول من أنّ وأخواتها يعمل عمل الفعل: علمتُ أنّ الطالبَ مجتهعٌ',
      },
      {
        'question': 'الصفة المشبهة باسم الفاعل تُشتق من:',
        'answers': ['الفعل الثلاثي', 'الفعل غير الثلاثي', 'كليهما'],
        'correct': 2,
        'explanation': 'الصفة المشبهة تُشتق من الفعل الثلاثي وغير الثلاثي: كاتب، قارئ',
      },
      {
        'question': 'اسم الفاعل يُعرب إعراب:',
        'answers': ['الفعل', 'الاسم', 'حسب موقعه'],
        'correct': 1,
        'explanation': 'اسم الفاعل يُعرب إعراب الاسم: الكاتبُ مجتهدٌ',
      },
      {
        'question': 'اسم المفعول يُعرب إعراب:',
        'answers': ['الفعل', 'الاسم', 'حسب موقعه'],
        'correct': 1,
        'explanation': 'اسم المفعول يُعرب إعراب الاسم: المكتوبُ واضحٌ',
      },
    ];
  }

  void _startTimer() {
    _timerActive = true;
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
          _timerActive = false;
          timer.cancel();
          _handleTimeUp();
        }
      });
    });
  }

  void _handleTimeUp() {
    if (!_answered && !_quizFinished) {
      setState(() {
        _answered = true;
        _userSelectedAnswers[_currentQuestion] = -1;
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _nextQuestion();
      });
    }
  }

  void _checkAnswer(int index) {
    if (_answered || _quizFinished) return;

    _timer.cancel();
    _timerActive = false;

    setState(() {
      _selectedAnswer = index;
      _userSelectedAnswers[_currentQuestion] = index;
      _answered = true;
      if (index == _questions[_currentQuestion]['correct']) {
        _score += 10;
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _nextQuestion();
    });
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

  // ✅ NEW: Finish button handler
  void _finishQuiz() {
    setState(() => _quizFinished = true);
    _timer.cancel();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('results').add({
        'userId': user.uid,
        'level': widget.level,
        'grade': widget.grade,
        'score': _score,
        'totalQuestions': _questions.length,
        'timestamp': FieldValue.serverTimestamp(),
        'answers': _userSelectedAnswers,
      });
    }
  }

  @override
  void dispose() {
    if (_timerActive) _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Color(0xFFD4AF37)),
          ),
        ),
      );
    }

    if (_quizFinished) {
      return _buildResultScreen();
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _showExitConfirmation();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${widget.level} - المرحلة ${widget.grade}',
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: const Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
          actions: [
            // ✅ Timer display
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _timeLeft <= 5 ? Colors.red : const Color(0xFFD4AF37),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_timeLeft ث',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // ✅ Finish button
            TextButton(
              onPressed: _showFinishConfirmation,
              child: const Text(
                'إنهاء',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A0A1A), Color(0xFF1A1A2E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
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
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 24),

                // Question Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _questions[_currentQuestion]['question'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),

                // Answer Buttons
                ...List.generate(
                  _questions[_currentQuestion]['answers'].length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildAnswerButton(index),
                  ),
                ),

                if (_answered) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _selectedAnswer == _questions[_currentQuestion]['correct']
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedAnswer == _questions[_currentQuestion]['correct']
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    child: Text(
                      _questions[_currentQuestion]['explanation'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Cairo',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerButton(int index) {
    final isCorrect = index == _questions[_currentQuestion]['correct'];
    final isSelected = _selectedAnswer == index;

    Color buttonColor;
    Color borderColor;

    if (!_answered) {
      buttonColor = Colors.white.withValues(alpha: 0.05);
      borderColor = Colors.white.withValues(alpha: 0.1);
    } else if (isCorrect) {
      buttonColor = Colors.green.withValues(alpha: 0.2);
      borderColor = Colors.green;
    } else if (isSelected && !isCorrect) {
      buttonColor = Colors.red.withValues(alpha: 0.2);
      borderColor = Colors.red;
    } else {
      buttonColor = Colors.white.withValues(alpha: 0.05);
      borderColor = Colors.white.withValues(alpha: 0.1);
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _answered ? null : () => _checkAnswer(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          disabledBackgroundColor: buttonColor,
          disabledForegroundColor: Colors.white,
        ),
        child: Row(
          children: [
            if (_answered) ...[
              Icon(
                isCorrect ? Icons.check_circle : (isSelected ? Icons.cancel : null),
                color: isCorrect ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                _questions[_currentQuestion]['answers'][index],
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final percentage = (_score / (_questions.length * 10)) * 100;

    return Scaffold(
      body: Container(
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
                  Icon(
                    percentage >= 60 ? Icons.emoji_events : Icons.school,
                    size: 80,
                    color: const Color(0xFFD4AF37),
                  ),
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

                  // Review Answers
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'مراجعة الإجابات',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...List.generate(_questions.length, (index) {
                          final userAnswer = _userSelectedAnswers[index];
                          final correctAnswer = _questions[index]['correct'];
                          final isCorrect = userAnswer == correctAnswer;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isCorrect 
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isCorrect ? Colors.green : Colors.red,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isCorrect ? Icons.check_circle : Icons.cancel,
                                  color: isCorrect ? Colors.green : Colors.red,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'س ${index + 1}: ${_questions[index]['question']}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontFamily: 'Cairo',
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'إجابتك: ${userAnswer != null && userAnswer != -1 ? _questions[index]['answers'][userAnswer] : 'لم تجب'}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.7),
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                      Text(
                                        'الصحيحة: ${_questions[index]['answers'][correctAnswer]}',
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontFamily: 'Cairo',
                                        ),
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
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.home),
                    label: const Text(
                      'العودة للرئيسية',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text(
          'تأكيد الخروج',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cairo',
          ),
        ),
        content: const Text(
          'هل تريد الخروج من الاختبار؟ سيتم فقدان تقدمك.',
          style: TextStyle(
            color: Colors.white70,
            fontFamily: 'Cairo',
          ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'خروج',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ NEW: Finish confirmation dialog
  void _showFinishConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text(
          'إنهاء الاختبار',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cairo',
          ),
        ),
        content: Text(
          'هل تريد إنهاء الاختبار الآن؟\nلقد أجبت على ${_userSelectedAnswers.length} من ${_questions.length} سؤال.',
          style: const TextStyle(
            color: Colors.white70,
            fontFamily: 'Cairo',
          ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              foregroundColor: Colors.black,
            ),
            child: const Text(
              'إنهاء',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
