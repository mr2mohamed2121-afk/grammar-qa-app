import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/services/db_helper.dart';
import 'package:grammar_qa_app/features/ai_tutor/presentation/screens/ai_chat_page.dart';
import 'package:grammar_qa_app/features/ai_tutor/presentation/screens/stage_lessons_page.dart';

class MainSectionsPage extends StatefulWidget {
  const MainSectionsPage({super.key});

  @override
  State<MainSectionsPage> createState() => _MainSectionsPageState();
}

class _MainSectionsPageState extends State<MainSectionsPage> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  bool _isLoading = true;
  int _primaryCount = 0;
  int _prepCount = 0;
  int _secondaryCount = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_loadCounts());
  }

  Future<void> _loadCounts() async {
    try {
      final primary = await _db.getLessonCount('primary');
      final prep = await _db.getLessonCount('prep');
      final secondary = await _db.getLessonCount('secondary');

      if (mounted) {
        setState(() {
          _primaryCount = primary;
          _prepCount = prep;
          _secondaryCount = secondary;
          _isLoading = false;
        });
      }
    } on Exception {
      debugPrint(r'Error loading counts: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    final results = await _db.searchLessons(query);
    if (mounted && results.isNotEmpty) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const StageLessonsPage(
            stageName: '\u0646\u062a\u0627\u0626\u062c \u0627\u0644\u0628\u062d\u062b: "\$query"',
            stageKey: 'search',
            stageColor: Colors.amber,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          '\u0623\u0633\u062a\u0627\u0630 \u0627\u0644\u0646\u062d\u0648 \u0627\u0644\u0639\u0631\u0628\u064a',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.amber),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AiChatPage()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : RefreshIndicator(
              onRefresh: _loadCounts,
              color: Colors.amber,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: '\u0627\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0642\u0648\u0627\u0639\u062f...',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: IconButton(
                            icon: const Icon(Icons.search, color: Colors.amber),
                            onPressed: () => unawaited(_search(_searchController.text)),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(16),
                        ),
                        onSubmitted: (value) => unawaited(_search(value)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildStageCard(
                      '\u0627\u0644\u0645\u0631\u062d\u0644\u0629 \u0627\u0644\u0627\u0628\u062a\u062f\u0627\u0626\u064a\u0629',
                      '\u0627\u0644\u0635\u0641\u0648\u0641 \u0627\u0644\u0627\u0628\u062a\u062f\u0627\u0626\u064a\u0629',
                      'primary',
                      _primaryCount,
                      Colors.green,
                      Icons.school,
                    ),
                    const SizedBox(height: 16),
                    _buildStageCard(
                      '\u0627\u0644\u0645\u0631\u062d\u0644\u0629 \u0627\u0644\u0625\u0639\u062f\u0627\u062f\u064a\u0629',
                      '\u0627\u0644\u0635\u0641 \u0627\u0644\u0623\u0648\u0644 \u0648\u0627\u0644\u062b\u0627\u0646\u064a \u0648\u0627\u0644\u062b\u0627\u0644\u062b \u0627\u0644\u0625\u0639\u062f\u0627\u062f\u064a',
                      'prep',
                      _prepCount,
                      Colors.orange,
                      Icons.book,
                    ),
                    const SizedBox(height: 16),
                    _buildStageCard(
                      '\u0627\u0644\u0645\u0631\u062d\u0644\u0629 \u0627\u0644\u062b\u0627\u0646\u0648\u064a\u0629 \u0627\u0644\u0639\u0627\u0645\u0629',
                      '\u0627\u0644\u0635\u0641 \u0627\u0644\u0623\u0648\u0644 \u0648\u0627\u0644\u062b\u0627\u0646\u064a \u0648\u0627\u0644\u062b\u0627\u0644\u062b \u0627\u0644\u062b\u0627\u0646\u0648\u064a',
                      'secondary',
                      _secondaryCount,
                      Colors.red,
                      Icons.menu_book,
                    ),
                  ],
                ),
              ),
            ),
    );

  Widget _buildStageCard(
    String title,
    String subtitle,
    String stage,
    int count,
    Color color,
    IconData icon,
  ) => GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => StageLessonsPage(
              stageName: title,
              stageKey: stage,
              stageColor: color,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '\$count \u062f\u0631\u0633',
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 20),
          ],
        ),
      ),
    );
}
