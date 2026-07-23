import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:grammar_qa_app/core/services/gemini_service.dart';
import 'package:grammar_qa_app/core/services/openai_service.dart';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];

  final GeminiService _geminiService = GetIt.instance<GeminiService>();
  final OpenAIService _openaiService = GetIt.instance<OpenAIService>();

  bool _useGemini = true;
  bool _isLoading = false;
  bool _isGeminiConnected = false;
  bool _isOpenAIConnected = false;

  final List<String> _quickQuestions = [
    'ما هو المبتدأ والخبر؟',
    'كيف أعرف الفاعل؟',
    'ما الفرق بين المفعول به والمفعول المطلق؟',
    'شرح كان وأخواتها',
    'ما هي علامات الإعراب؟',
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_checkConnections());
  }

  Future<void> _checkConnections() async {
    setState(() {
      _isGeminiConnected = _geminiService.isInitialized;
      _isOpenAIConnected = _openaiService.isInitialized;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) {
      return;
    }

    setState(() {
      _messages.add({
        'role': 'user',
        'content': message,
        'timestamp': DateTime.now(),
      });
      _isLoading = true;
    });

    _messageController.clear();
    unawaited(_scrollToBottom());

    var response = '';
    var usedAI = '';
    var isError = false;

    try {
      if (_useGemini && _isGeminiConnected) {
        response = await _geminiService.generateContent(message);
        usedAI = 'Gemini';
      } else if (_isOpenAIConnected) {
        response = await _openaiService.generateContent(message);
        usedAI = 'OpenAI';
      } else if (_isGeminiConnected) {
        response = await _geminiService.generateContent(message);
        usedAI = 'Gemini (fallback)';
      } else if (_isOpenAIConnected) {
        response = await _openaiService.generateContent(message);
        usedAI = 'OpenAI (fallback)';
      } else {
        response =
            'لا توجد خدمة AI متاحة. استخدم وضع المكتبة الرقمية من القائمة الرئيسية.';
        isError = true;
      }
    } on Exception catch (_) {
      debugPrint('Primary AI failed');
      try {
        if (_useGemini && _isOpenAIConnected) {
          response = await _openaiService.generateContent(message);
          usedAI = 'OpenAI (fallback)';
        } else if (!_useGemini && _isGeminiConnected) {
          response = await _geminiService.generateContent(message);
          usedAI = 'Gemini (fallback)';
        } else {
          response = 'عذراً، خدمة AI غير متاحة. استخدم وضع المكتبة الرقمية.';
          isError = true;
        }
      } on Exception catch (_) {
        debugPrint('Fallback AI also failed');
        response = 'عذراً، خدمة AI غير متاحة. استخدم وضع المكتبة الرقمية.';
        isError = true;
      }
    }

    setState(() {
      _messages.add({
        'role': 'assistant',
        'content': response,
        'timestamp': DateTime.now(),
        'ai': usedAI,
        'isError': isError,
      });
      _isLoading = false;
    });

    unawaited(_scrollToBottom());
  }

  Future<void> _scrollToBottom() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _toggleAI() => setState(() => _useGemini = !_useGemini);

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.smart_toy, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أستاذ النحو الذكي',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _useGemini
                            ? (_isGeminiConnected ? Colors.green : Colors.red)
                            : (_isOpenAIConnected ? Colors.green : Colors.red),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _useGemini ? 'Gemini' : 'OpenAI',
                      style: TextStyle(
                        color: _useGemini
                            ? (_isGeminiConnected ? Colors.green : Colors.red)
                            : (_isOpenAIConnected ? Colors.green : Colors.red),
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton.icon(
            onPressed: _toggleAI,
            icon: Icon(
              Icons.swap_horiz,
              color: _useGemini ? const Color(0xFFD4AF37) : Colors.blue,
            ),
            label: Text(
              _useGemini ? 'OpenAI' : 'Gemini',
              style: TextStyle(
                color: _useGemini ? const Color(0xFFD4AF37) : Colors.blue,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFD4AF37)),
            onPressed: () => unawaited(_checkConnections()),
            tooltip: 'إعادة الاتصال',
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isGeminiConnected && !_isOpenAIConnected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.red.withValues(alpha: 0.2),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'لا توجد خدمة AI متصلة - استخدم وضع المكتبة الرقمية من القائمة الرئيسية',
                      style: TextStyle(color: Colors.red, fontFamily: 'Cairo'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          if (_messages.isEmpty)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(Icons.smart_toy,
                          size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'أهلاً بيك! أنا أستاذ النحو الذكي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'اسألني أي سؤال في النحو والصرف والبلاغة',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مستخدم: ${_useGemini ? "Gemini" : "OpenAI"}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        fontFamily: 'Cairo',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'أسئلة شائعة:',
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickQuestions.map((question) => ActionChip(
                          label: Text(
                            question,
                            style: const TextStyle(
                                fontFamily: 'Cairo', fontSize: 12),
                          ),
                          backgroundColor: const Color(0xFF2A2A2A),
                          side: const BorderSide(color: Color(0xFF9C27B0)),
                          onPressed: () => unawaited(_sendMessage(question)),
                        )).toList(),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
              ),
            ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.smart_toy,
                        size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFFD4AF37)),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'يفكر...',
                    style: TextStyle(
                        color: Colors.white54, fontFamily: 'Cairo'),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              border:
                  Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(
                        color: Colors.white, fontFamily: 'Cairo'),
                    decoration: InputDecoration(
                      hintText: 'اكتب سؤالك هنا...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF2A2A2A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) => unawaited(_sendMessage(value)),
                  ),
                ),
                const SizedBox(width: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: IconButton(
                    onPressed: () => unawaited(_sendMessage(_messageController.text)),
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';
    final isError = message['isError'] == true;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          gradient: isUser
              ? const LinearGradient(
                  colors: [Color(0xFFD4AF37), Color(0xFF8B6914)],
                )
              : isError
                  ? LinearGradient(colors: [
                      Colors.red.withValues(alpha: 0.3),
                      Colors.red.withValues(alpha: 0.1),
                    ])
                  : const LinearGradient(
                      colors: [Color(0xFF2A2A2A), Color(0xFF1A1A1A)],
                    ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          border: !isUser
              ? Border.all(
                  color: isError ? Colors.red : const Color(0xFF9C27B0))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUser ? Icons.person : Icons.smart_toy,
                  size: 16,
                  color: isUser ? Colors.black : const Color(0xFF9C27B0),
                ),
                const SizedBox(width: 6),
                Text(
                  isUser ? 'أنت' : 'أستاذ النحو',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isUser ? Colors.black : const Color(0xFF9C27B0),
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message['content'] as String,
              style: TextStyle(
                color: isUser ? Colors.black : Colors.white,
                fontFamily: 'Cairo',
                fontSize: 14,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message['timestamp'] as DateTime),
              style: TextStyle(
                fontSize: 10,
                color: isUser
                    ? Colors.black.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}
