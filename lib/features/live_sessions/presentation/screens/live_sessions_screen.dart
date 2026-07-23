// lib/features/live_sessions/presentation/screens/live_sessions_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LiveSessionScreen extends StatefulWidget {
  const LiveSessionScreen({super.key});

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> {
  DateTime _selectedDate = DateTime.now();
  int _selectedSessionsCount = 1;
  TimeOfDay? _customTime;
  final _notesController = TextEditingController();

  // ✅ الأسعار (بالجنيه المصري)
  final Map<int, double> _sessionPrices = {
    1: 100.0, // جلسة واحدة: 100 جنيه
    2: 180.0, // جلستان: 180 جنيه (خصم 10%)
    3: 250.0, // 3 جلسات: 250 جنيه (خصم ~17%)
    4: 320.0, // 4 جلسات: 320 جنيه
    5: 400.0, // 5 جلسات: 400 جنيه
  };

  // ✅ المواعيد المتاحة (من 9 مساءً بتوقيت مصر)
  final List<String> _availableTimeSlots = [
    '21:00 - 22:00', // 9:00 - 10:00 مساءً
    '22:00 - 23:00', // 10:00 - 11:00 مساءً
    '23:00 - 00:00', // 11:00 - 12:00 منتصف الليل
  ];

  String? _selectedTimeSlot;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double get _totalPrice => _sessionPrices[_selectedSessionsCount] ?? 100.0;

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        title: const Text(
          'الدروس المباشرة',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFD4AF37)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ عنوان الشاشة
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.live_tv, size: 48, color: Color(0xFFD4AF37)),
                  SizedBox(height: 12),
                  Text(
                    'حجز جلسات النحو المباشرة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'احجز موعداً مباشراً للدرس مع أستاذ النحو العربية',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ✅ اختيار عدد الجلسات
            const Text(
              'عدد الجلسات:',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sessionPrices.entries.map((entry) {
                final count = entry.key;
                final price = entry.value;
                final isSelected = _selectedSessionsCount == count;

                return ChoiceChip(
                  label: Text(
                    '$count ${count == 1 ? 'جلسة' : 'جلسات'} - ${price.toStringAsFixed(0)} ج.م',
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedSessionsCount = count);
                  },
                  selectedColor: const Color(0xFFD4AF37),
                  backgroundColor: const Color(0xFF1A1A1A),
                  side: BorderSide(
                    color:
                        isSelected ? const Color(0xFFD4AF37) : Colors.white24,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ✅ اختيار التاريخ
            const Text(
              'اختر التاريخ:',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left,
                            color: Color(0xFFD4AF37),),
                        onPressed: () {
                          setState(() {
                            _selectedDate =
                                _selectedDate.add(const Duration(days: 1));
                          });
                        },
                      ),
                      Text(
                        DateFormat('EEEE، d MMMM yyyy', 'ar')
                            .format(_selectedDate),
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right,
                            color: Color(0xFFD4AF37),),
                        onPressed: () {
                          if (_selectedDate.isAfter(DateTime.now())) {
                            setState(() {
                              _selectedDate = _selectedDate
                                  .subtract(const Duration(days: 1));
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // ✅ التقويم المصغر
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 7,
                      itemBuilder: (context, index) {
                        final date = DateTime.now().add(Duration(days: index));
                        final isSelected = date.day == _selectedDate.day &&
                            date.month == _selectedDate.month;

                        return GestureDetector(
                          onTap: () => setState(() => _selectedDate = date),
                          child: Container(
                            width: 50,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFD4AF37)
                                  : const Color(0xFF16213E),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('EEE', 'ar').format(date),
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.black
                                        : Colors.white70,
                                    fontSize: 12,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.black
                                        : Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ✅ اختيار الوقت (من 9 مساءً)
            const Text(
              'اختر الوقت (بتوقيت مصر):',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._availableTimeSlots.map((slot) {
                  final isSelected =
                      _selectedTimeSlot == slot && _customTime == null;
                  return ChoiceChip(
                    label: Text(
                      slot,
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _selectedTimeSlot = slot;
                        _customTime = null;
                      });
                    },
                    selectedColor: const Color(0xFFD4AF37),
                    backgroundColor: const Color(0xFF1A1A1A),
                  );
                }),
                // ✅ زر "وقت مخصص"
                ActionChip(
                  label: const Text(
                    'وقت مخصص ⏰',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  onPressed: _pickCustomTime,
                  backgroundColor: const Color(0xFF16213E),
                  side: const BorderSide(color: Color(0xFFD4AF37)),
                ),
              ],
            ),
            if (_customTime != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'الوقت المختار: ${_customTime!.format(context)}',
                  style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // ✅ مربع وصف الدرس المطلوب
            const Text(
              'اشرح لنا ما تحتاجه في الحصة:',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
              decoration: InputDecoration(
                hintText:
                    'مثال: أحتاج شرح الإعراب الكامل للفعل المضارع مع التدريبات العملية...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontFamily: 'Cairo',
                  fontSize: 14,
                ),
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(color: Color(0xFFD4AF37)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ✅ ملخص الحجز
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  _buildSummaryRow('عدد الجلسات:', '$_selectedSessionsCount'),
                  _buildSummaryRow('التاريخ:',
                      DateFormat('yyyy/MM/dd').format(_selectedDate),),
                  _buildSummaryRow(
                    'الوقت:',
                    _customTime != null
                        ? _customTime!.format(context)
                        : (_selectedTimeSlot ?? 'لم يُختار'),
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  _buildSummaryRow(
                    'السعر الإجمالي:',
                    '${_totalPrice.toStringAsFixed(0)} ج.م',
                    isTotal: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ✅ زر تأكيد الحجز
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'تأكيد الحجز',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.white : Colors.white70,
              fontFamily: 'Cairo',
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? const Color(0xFFD4AF37) : Colors.white,
              fontFamily: 'Cairo',
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );

  // ✅ اختيار وقت مخصص
  Future<void> _pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 21, minute: 0), // 9:00 PM default
      builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: const TimePickerThemeData(
              backgroundColor: Color(0xFF1A1A2E),
              hourMinuteTextColor: Colors.white,
              dialHandColor: Color(0xFFD4AF37),
              dialBackgroundColor: Color(0xFF16213E),
              dayPeriodTextColor: Colors.white,
            ),
          ),
          child: child!,
        ),
    );

    if (picked != null) {
      setState(() {
        _customTime = picked;
        _selectedTimeSlot = null;
      });
    }
  }

  // ✅ تأكيد الحجز
  void _confirmBooking() {
    if (_selectedTimeSlot == null && _customTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار وقت للجلسة',
              style: TextStyle(fontFamily: 'Cairo'),),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // TODO: Send booking to Firestore or backend
    final bookingData = {
      'sessionsCount': _selectedSessionsCount,
      'date': _selectedDate,
      'time': _customTime != null
          ? '${_customTime!.hour.toString().padLeft(2, '0')}:${_customTime!.minute.toString().padLeft(2, '0')}'
          : _selectedTimeSlot,
      'notes': _notesController.text,
      'totalPrice': _totalPrice,
      'teacherName': 'أستاذ النحو العربية', // ✅ اسمك أنت بس
      'status': 'pending',
    };

    // Show confirmation
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFD4AF37)),
        ),
        title: const Text(
          'تم تأكيد الحجز!',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            Text(
              'تم حجز $_selectedSessionsCount جلسة مع أستاذ النحو العربية',
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Cairo',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'التاريخ: ${DateFormat('yyyy/MM/dd').format(_selectedDate)}',
              style:
                  const TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
            ),
            Text(
              'الوقت: ${_customTime != null ? _customTime!.format(context) : _selectedTimeSlot}',
              style:
                  const TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
            ),
            const SizedBox(height: 8),
            Text(
              'السعر: ${_totalPrice.toStringAsFixed(0)} ج.م',
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to home
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              foregroundColor: Colors.black,
            ),
            child: const Text('حسناً', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }
}
