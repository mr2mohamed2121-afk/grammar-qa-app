import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/services/db_helper.dart';
import 'package:share_plus/share_plus.dart';

class LessonDetailPage extends StatefulWidget {
  const LessonDetailPage({required this.lesson, super.key});
  final Map<String, dynamic> lesson;

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  double _fontSize = 18;
  bool _isFavorite = false;

  int get _lessonId {
    final id = widget.lesson['id'];
    if (id is int) {
      return id;
    }
    if (id is String) {
      return int.parse(id);
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0A),
    appBar: AppBar(
      backgroundColor: const Color(0xFF1A1A2E),
      title: Text(widget.lesson['title'] as String? ?? '', style: const TextStyle(color: Colors.white, fontSize: 16)),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(
            _isFavorite ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite ? Colors.red : Colors.white,
          ),
          onPressed: () => unawaited(_toggleFavorite()),
        ),
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: () => unawaited(_shareLesson()),
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove, color: Colors.white),
                onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(12, 32)),
              ),
              Text('حجم الخط', style: TextStyle(color: Colors.grey[400])),
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(12, 32)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCard('الشرح', widget.lesson['content'] as String? ?? '', Colors.blue, Icons.menu_book),
          const SizedBox(height: 16),
          if (widget.lesson['tricks'] != null && (widget.lesson['tricks'] as String).isNotEmpty)
            _buildCard('تركات الامتحان', widget.lesson['tricks'] as String, Colors.orange, Icons.warning_amber),
          if (widget.lesson['tricks'] != null && (widget.lesson['tricks'] as String).isNotEmpty)
            const SizedBox(height: 16),
          if (widget.lesson['examples'] != null && (widget.lesson['examples'] as String).isNotEmpty)
            _buildCard('أمثلة', widget.lesson['examples'] as String, Colors.green, Icons.edit),
          if (widget.lesson['examples'] != null && (widget.lesson['examples'] as String).isNotEmpty)
            const SizedBox(height: 16),
          if (widget.lesson['tags'] != null && (widget.lesson['tags'] as String).isNotEmpty)
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: (widget.lesson['tags'] as String)
                  .split(' ')
                  .where((t) => t.isNotEmpty)
                  .map(
                    (tag) => Chip(
                      label: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 12)),
                      backgroundColor: const Color(0xFF1A1A2E),
                      side: const BorderSide(color: Colors.amber),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_checkFavorite());
  }

  Widget _buildCard(String title, String content, Color color, IconData icon) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF1A1A2E),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Icon(icon, color: color, size: 20),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: TextStyle(color: Colors.white, fontSize: _fontSize, height: 1.8),
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
      ],
    ),
  );

  Future<void> _checkFavorite() async {
    final fav = await DatabaseHelper.instance.isFavorite(_lessonId);
    if (mounted) {
      setState(() => _isFavorite = fav);
    }
  }

  Future<void> _shareLesson() async {
    final title = widget.lesson['title'] as String? ?? '';
    final content = widget.lesson['content'] as String? ?? '';
    final tricks = widget.lesson['tricks'] as String? ?? 'لا يوجد';
    final examples = widget.lesson['examples'] as String? ?? 'لا يوجد';

    final text =
        '''
📚 $title

📝 الشرح:
$content

⚠️ تركات الامتحان:
$tricks

✍️ أمثلة:
$examples

📱 من تطبيق أستاذ النحو العربي
''';
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _toggleFavorite() async {
    final newValue = !_isFavorite;
    await DatabaseHelper.instance.toggleFavorite(_lessonId, isFavorite: newValue);
    if (mounted) {
      setState(() => _isFavorite = newValue);
    }
  }
}
