import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/services/db_helper.dart';
import 'package:grammar_qa_app/features/ai_tutor/presentation/screens/lesson_detail_page.dart';

class StageLessonsPage extends StatefulWidget {
  const StageLessonsPage({required this.stageName, required this.stageKey, required this.stageColor, super.key});
  final String stageName;
  final String stageKey;
  final Color stageColor;

  @override
  State<StageLessonsPage> createState() => _StageLessonsPageState();
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.lesson, required this.stageColor});
  final Map<String, dynamic> lesson;
  final Color stageColor;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: const Color(0xFF1A1A1A),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: stageColor.withValues(alpha: 0.3)),
    ),
    child: InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonDetailPage(lesson: lesson))),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [stageColor, stageColor.withValues(alpha: 0.6)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.menu_book, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    lesson['title'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (lesson['is_favorite'] == 1) const Icon(Icons.favorite, color: Colors.red, size: 18),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              lesson['content'] as String,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontFamily: 'Cairo', fontSize: 13),
            ),
            if (lesson['tricks'] != null && (lesson['tricks'] as String).isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '\u064a\u0648\u062c\u062f \u062a\u0631\u064a\u0643\u0627\u062a \u0645\u0647\u0645\u0629',
                        style: TextStyle(color: Colors.amber.withValues(alpha: 0.8), fontFamily: 'Cairo', fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _StageLessonsPageState extends State<StageLessonsPage> {
  List<Map<String, dynamic>> _lessons = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0A),
    appBar: AppBar(
      title: Text(
        widget.stageName,
        style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
      ),
      backgroundColor: const Color(0xFF0A0A0A),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
            decoration: InputDecoration(
              hintText: '\u0627\u0628\u062d\u062b \u0641\u064a \${widget.stageName}...',
              hintStyle: const TextStyle(color: Colors.white38, fontFamily: 'Cairo'),
              prefixIcon: Icon(Icons.search, color: widget.stageColor),
              filled: true,
              fillColor: const Color(0xFF1A1A1A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: widget.stageColor, width: 2),
              ),
            ),
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
              : _lessons.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 60, color: Colors.white.withValues(alpha: 0.2)),
                      const SizedBox(height: 16),
                      Text(
                        '\u0644\u0627 \u062a\u0648\u062c\u062f \u062f\u0631\u0648\u0633 \u0641\u064a \u0647\u0630\u0647 \u0627\u0644\u0645\u0631\u062d\u0644\u0629',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontFamily: 'Cairo', fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _lessons.length,
                  itemBuilder: (context, index) => _LessonCard(lesson: _lessons[index], stageColor: widget.stageColor),
                ),
        ),
      ],
    ),
  );

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    final lessons = await DatabaseHelper.instance.getLessonsByStage(widget.stageKey);
    setState(() {
      _lessons = lessons;
      _isLoading = false;
    });
  }

  Future<void> _onSearchChanged(String query) async {
    if (query.trim().isEmpty) {
      _loadLessons();
      return;
    }
    setState(() => _isLoading = true);
    final results = await DatabaseHelper.instance.searchLessons(query);
    final filtered = results.where((l) => l['stage'] == widget.stageKey).toList();
    setState(() {
      _lessons = filtered;
      _isLoading = false;
    });
  }
}
