import 'dart:io';
import 'dart:math' show cos, pi, sin;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class CertificateScreen extends StatefulWidget {

  const CertificateScreen({
    required this.userName, required this.level, required this.percentage, required this.completionDate, super.key,
  });
  final String userName;
  final String level;
  final double percentage;
  final DateTime completionDate;

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _grade {
    if (widget.percentage >= 95) return 'ممتاز مرتفع';
    if (widget.percentage >= 90) return 'ممتاز';
    if (widget.percentage >= 85) return 'جيد جداً مرتفع';
    if (widget.percentage >= 80) return 'جيد جداً';
    if (widget.percentage >= 75) return 'جيد مرتفع';
    if (widget.percentage >= 70) return 'جيد';
    if (widget.percentage >= 65) return 'مقبول مرتفع';
    if (widget.percentage >= 60) return 'مقبول';
    return 'ضعيف';
  }

  String get _gradeEmoji {
    if (widget.percentage >= 90) return '🏆';
    if (widget.percentage >= 80) return '🥇';
    if (widget.percentage >= 70) return '🥈';
    if (widget.percentage >= 60) return '🥉';
    return '📚';
  }

  void _drawIslamicStarPdf(
      PdfGraphics graphics, double x, double y, double radius,) {
    const points = 8;
    final innerRadius = radius * 0.7;
    var first = true;
    for (var i = 0; i < points * 2; i++) {
      final angle = (i * pi) / points;
      final r = i.isEven ? radius : innerRadius;
      final px = x + r * cos(angle);
      final py = y + r * sin(angle);
      if (first) {
        graphics.moveTo(px, py);
        first = false;
      } else {
        graphics.lineTo(px, py);
      }
    }
    graphics.closePath();
    graphics.strokePath();
  }

  Future<pw.Document> _generatePdf() async {
    final pdf = pw.Document();
    final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final boldFontData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
    final cairoFont = pw.Font.ttf(fontData);
    final cairoBold = pw.Font.ttf(boldFontData);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => pw.Container(
            width: double.infinity,
            height: double.infinity,
            decoration: pw.BoxDecoration(
              border:
                  pw.Border.all(color: PdfColor.fromHex('D4AF37'), width: 8),
            ),
            child: pw.Stack(
              children: [
                pw.Positioned.fill(
                  child: pw.Opacity(
                    opacity: 0.05,
                    child: pw.CustomPaint(
                      size: const PdfPoint(800, 600),
                      painter: (canvas, size) {
                        canvas.setStrokeColor(PdfColor.fromHex('D4AF37'));
                        canvas.setLineWidth(1);
                        for (double x = 0; x < size.x; x += 60) {
                          for (double y = 0; y < size.y; y += 60) {
                            _drawIslamicStarPdf(canvas, x, y, 15);
                          }
                        }
                      },
                    ),
                  ),
                ),
                pw.Center(
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Text('شهادة إتمام',
                          style: pw.TextStyle(
                              font: cairoBold,
                              fontSize: 48,
                              color: PdfColor.fromHex('D4AF37'),),),
                      pw.SizedBox(height: 10),
                      pw.Container(
                          width: 300,
                          height: 3,
                          color: PdfColor.fromHex('D4AF37'),),
                      pw.SizedBox(height: 30),
                      pw.Text('تُمنح هذه الشهادة إلى',
                          style: pw.TextStyle(
                              font: cairoFont,
                              fontSize: 20,
                              color: PdfColor.fromHex('333333'),),),
                      pw.SizedBox(height: 15),
                      pw.Text(widget.userName,
                          style: pw.TextStyle(
                              font: cairoBold,
                              fontSize: 36,
                              color: PdfColor.fromHex('0D0D0D'),),),
                      pw.SizedBox(height: 20),
                      pw.Text('لإتمامه بنجاح اختبار قواعد اللغة العربية',
                          style: pw.TextStyle(
                              font: cairoFont,
                              fontSize: 18,
                              color: PdfColor.fromHex('555555'),),),
                      pw.SizedBox(height: 10),
                      pw.Text('المستوى: ${widget.level}',
                          style: pw.TextStyle(
                              font: cairoFont,
                              fontSize: 18,
                              color: PdfColor.fromHex('555555'),),),
                      pw.SizedBox(height: 10),
                      pw.Text(
                          'النسبة: ${widget.percentage.toStringAsFixed(1)}%',
                          style: pw.TextStyle(
                              font: cairoBold,
                              fontSize: 24,
                              color: PdfColor.fromHex('2E7D32'),),),
                      pw.SizedBox(height: 10),
                      pw.Text('التقدير: $_grade',
                          style: pw.TextStyle(
                              font: cairoBold,
                              fontSize: 22,
                              color: PdfColor.fromHex('D4AF37'),),),
                      pw.SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ),
    );
    return pdf;
  }

  Future<void> _printCertificate() async {
    setState(() => _isGenerating = true);
    final pdf = await _generatePdf();
    await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),);
    setState(() => _isGenerating = false);
  }

  Future<void> _shareCertificate() async {
    setState(() => _isGenerating = true);
    final pdf = await _generatePdf();
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/certificate.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([XFile(file.path)],
        text: 'شهادة إتمام مستوى في النحو العربي',);
    setState(() => _isGenerating = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        title: const Text('شهادتك',
            style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                color: Colors.white,),),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: const Color(0xFFD4AF37), width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(_gradeEmoji, style: const TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        const Text(
                          'تهانينا ومبارك النجاح!',
                          style: TextStyle(
                              color: Color(0xFFD4AF37),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',),
                        ),
                        const SizedBox(height: 12),
                        Text('الطالب: ${widget.userName}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontFamily: 'Cairo',),),
                        Text('المستوى: ${widget.level}',
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                fontFamily: 'Cairo',),),
                        Text('النسبة: ${widget.percentage.toStringAsFixed(1)}%',
                            style: const TextStyle(
                                color: Colors.green,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',),),
                        Text('التقدير: $_grade',
                            style: const TextStyle(
                                color: Color(0xFFD4AF37),
                                fontSize: 18,
                                fontFamily: 'Cairo',),),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              if (_isGenerating)
                const CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),)
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _printCertificate,
                      icon: const Icon(Icons.print, color: Colors.black),
                      label: const Text('طباعة وحفظ',
                          style: TextStyle(
                              color: Colors.black,
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,),),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12,),),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _shareCertificate,
                      icon: const Icon(Icons.share, color: Colors.black),
                      label: const Text('مشاركة',
                          style: TextStyle(
                              color: Colors.black,
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,),),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12,),),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
}
