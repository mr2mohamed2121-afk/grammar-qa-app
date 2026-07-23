import 'package:flutter/material.dart';
import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({
    required this.lesson,
    required this.levelColor,
    super.key,
  });
  final LessonEntity lesson;
  final Color levelColor;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  bool _isCompleted = false;
  double _scrollProgress = 0;

  @override
  Widget build(BuildContext context) {
    // ⭐ نختار الشرح: detailedContent لو موجود، ولا content العادي
    final displayContent = widget.lesson.detailedContent ?? widget.lesson.content;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        title: Text(
          widget.lesson.title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: Color(0xFFD4AF37)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم الحفظ في المفضلة',
                    style: TextStyle(fontFamily: 'Cairo'),
                  ),
                  backgroundColor: Color(0xFF1E3A5F),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _scrollProgress,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(widget.levelColor),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification) {
                  setState(() {
                    _scrollProgress = notification.metrics.maxScrollExtent > 0
                        ? notification.metrics.pixels / notification.metrics.maxScrollExtent
                        : 0.0;
                  });
                }
                return true;
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ العنوان
                    Text(
                      widget.lesson.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ✅ معلومات الدرس
                    Row(
                      children: [
                        Icon(
                          Icons.timer,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          r'${widget.lesson.duration} دقيقة',
                          style: TextStyle(
                            color: Colors.white70,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(width: 20),
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: Color(0xFFD4AF37),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          r'${widget.lesson.points} نقطة',
                          style: TextStyle(
                            color: Colors.white70,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32, color: Colors.white10),

                    // ✅ ⭐ الشرح (detailedContent أو content)
                    Text(
                      displayContent,
                      style: TextStyle(
                        height: 1.8,
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ✅ زر إكمال الدرس
                    if (!_isCompleted)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _isCompleted = true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  r'رائع! حصلت على ${widget.lesson.points} نقطة!',
                                  style: TextStyle(fontFamily: 'Cairo'),
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.check_circle,
                            color: Colors.black,
                          ),
                          label: const Text(
                            'أكملت الدرس',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              r'تم إكمال الدرس! +${widget.lesson.points} نقطة',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
