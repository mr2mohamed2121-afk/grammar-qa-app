import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:injectable/injectable.dart';

class BookingResult {
  factory BookingResult.error(String message) => BookingResult._(success: false, message: message);

  factory BookingResult.success(String bookingId, String message) =>
      BookingResult._(success: true, bookingId: bookingId, message: message);

  BookingResult._({required this.success, required this.message, this.bookingId});
  final bool success;
  final String? bookingId;
  final String message;
}

@lazySingleton
class LiveSessionService {
  LiveSessionService(this._firestore, this._functions);

  static const Map<String, Map<String, dynamic>> sessionPlans = {
    'single_session': {
      'name': 'حصة فردية',
      'description': 'حصة مباشرة واحدة مع الأستاذ',
      'priceUSD': 6.50,
      'priceEGP': 200,
      'duration': 60,
      'sessions': 1,
    },
    'pack_5': {
      'name': 'باقة 5 حصص',
      'description': '5 حصص مباشرة مع الأستاذ',
      'priceUSD': 26.00,
      'priceEGP': 800,
      'duration': 60,
      'sessions': 5,
      'savePercent': 20,
      'pricePerSession': 160,
    },
    'pack_10': {
      'name': 'باقة 10 حصص',
      'description': '10 حصص مباشرة مع الأستاذ',
      'priceUSD': 48.00,
      'priceEGP': 1500,
      'duration': 60,
      'sessions': 10,
      'savePercent': 25,
      'pricePerSession': 150,
    },
    'monthly_unlimited': {
      'name': 'شهر غير محدود',
      'description': 'حصص غير محدودة لمدة شهر',
      'priceUSD': 80.00,
      'priceEGP': 2500,
      'duration': 60,
      'sessions': -1,
      'savePercent': 0,
    },
  };

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  Future<BookingResult> bookSession({
    required String userId,
    required String userName,
    required String userEmail,
    required TimeSlot slot,
    required String planId,
    required String paymentMethod,
  }) async {
    try {
      final slotDoc = await _firestore
          .collection('live_sessions')
          .doc('schedule')
          .collection('slots')
          .doc(slot.id)
          .get();

      if (slotDoc.exists && (slotDoc.data()?['isBooked'] as bool? ?? false)) {
        return BookingResult.error('هذا الموعد محجوز بالفعل، يرجى اختيار موعد آخر');
      }

      final bookingRef = _firestore.collection('session_bookings').doc();
      final booking = SessionBooking(
        id: bookingRef.id,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        slot: slot,
        planId: planId,
        status: 'pending_payment',
        createdAt: DateTime.now(),
      );

      await bookingRef.set(booking.toJson());

      await _firestore.collection('live_sessions').doc('schedule').collection('slots').doc(slot.id).update({
        'isBooked': true,
        'bookingId': bookingRef.id,
      });

      return BookingResult.success(bookingRef.id, 'تم حجز الموعد بنجاح، يرجى إتمام الدفع');
    } on Exception catch (_) {
      return BookingResult.error('حدث خطأ في الحجز');
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    final booking = await _firestore.collection('session_bookings').doc(bookingId).get();
    if (!booking.exists) {
      return;
    }

    final data = booking.data()!;
    final slotData = data['slot'] as Map<String, dynamic>?;
    final slotId = slotData?['id'] as String?;

    if (slotId == null) {
      return;
    }

    await _firestore.collection('live_sessions').doc('schedule').collection('slots').doc(slotId).update({
      'isBooked': false,
      'bookingId': null,
    });

    await _firestore.collection('session_bookings').doc(bookingId).update({
      'status': 'cancelled',
      'cancelledAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> confirmPayment(String bookingId) async {
    await _firestore.collection('session_bookings').doc(bookingId).update({
      'status': 'confirmed',
      'paidAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<TimeSlot>> getAvailableSlots(DateTime date) async {
    try {
      final snapshot = await _firestore
          .collection('live_sessions')
          .doc('schedule')
          .collection('slots')
          .where('date', isEqualTo: _formatDate(date))
          .where('isBooked', isEqualTo: false)
          .get();

      return snapshot.docs.map((doc) => TimeSlot.fromJson(doc.data())).toList();
    } on Exception {
      return _generateMockSlots(date);
    }
  }

  Future<int> getRemainingSessions(String userId) async {
    final snapshot = await _firestore.collection('session_packages').where('userId', isEqualTo: userId).get();

    var total = 0;
    for (final doc in snapshot.docs) {
      total += (doc.data()['remainingSessions'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  Future<String?> getSessionLink(String bookingId) async {
    final doc = await _firestore.collection('session_bookings').doc(bookingId).get();
    if (!doc.exists) {
      return null;
    }

    final data = doc.data()!;
    if (data['status'] != 'confirmed') {
      return null;
    }

    return data['sessionLink'] as String?;
  }

  Future<List<SessionBooking>> getUserBookings(String userId) async {
    final snapshot = await _firestore
        .collection('session_bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => SessionBooking.fromJson(doc.data())).toList();
  }

  Future<bool> hasAvailableSessions(String userId) async {
    final snapshot = await _firestore
        .collection('session_packages')
        .where('userId', isEqualTo: userId)
        .where('remainingSessions', isGreaterThan: 0)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  Future<PaymentResult> processSessionPayment({
    required String bookingId,
    required String planId,
    required String paymentMethod,
    String? email,
    String? phone,
  }) async {
    try {
      final plan = sessionPlans[planId];
      if (plan == null) {
        return PaymentResult.error('خطة غير صالحة');
      }

      if (paymentMethod == 'paymob') {
        final result = await _createPaymobPayment(
          amount: (plan['priceEGP'] as num).toDouble(),
          email: email ?? '',
          phone: phone ?? '',
          bookingId: bookingId,
        );

        if (result['success'] == true) {
          final paymentUrl = result['paymentUrl'] as String?;
          if (paymentUrl != null) {
            return PaymentResult.redirect(paymentUrl, bookingId);
          }
          return PaymentResult.error('رابط الدفع غير متوفر');
        } else {
          final errorMsg = result['error'] as String? ?? 'فشل إنشاء الدفع';
          return PaymentResult.error(errorMsg);
        }
      } else if (paymentMethod == 'iap') {
        return PaymentResult.inAppPurchase(bookingId: bookingId);
      }

      return PaymentResult.error('طريقة دفع غير صالحة');
    } on Exception catch (_) {
      return PaymentResult.error('خطأ في الدفع');
    }
  }

  Future<Map<String, dynamic>> _createPaymobPayment({
    required double amount,
    required String email,
    required String phone,
    required String bookingId,
  }) async {
    try {
      final callable = _functions.httpsCallable('createPaymobSessionPayment');
      final result = await callable.call<Map<String, dynamic>>({
        'amount': amount,
        'email': email,
        'phone': phone,
        'bookingId': bookingId,
      });
      return (result.data as Map<String, dynamic>?) ?? <String, dynamic>{};
    } on Exception catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  List<TimeSlot> _generateMockSlots(DateTime date) {
    final slots = <TimeSlot>[];
    const startHour = 16;
    const endHour = 21;

    for (var hour = startHour; hour < endHour; hour++) {
      slots.add(
        TimeSlot(
          id: 'slot_${date.day}_$hour',
          date: date,
          startTime: DateTime(date.year, date.month, date.day, hour),
          endTime: DateTime(date.year, date.month, date.day, hour + 1),
        ),
      );
    }

    return slots;
  }
}

class PaymentResult {
  factory PaymentResult.error(String message) => PaymentResult._(success: false, message: message);

  factory PaymentResult.inAppPurchase({required String bookingId}) =>
      PaymentResult._(success: true, bookingId: bookingId, isInAppPurchase: true, message: 'In-App Purchase required');

  factory PaymentResult.redirect(String url, String bookingId) =>
      PaymentResult._(success: true, paymentUrl: url, bookingId: bookingId, message: 'Redirect to payment');

  PaymentResult._({
    required this.success,
    required this.message,
    this.paymentUrl,
    this.bookingId,
    this.isInAppPurchase = false,
  });
  final bool success;
  final String? paymentUrl;
  final String? bookingId;
  final bool isInAppPurchase;
  final String message;
}

class SessionBooking {
  SessionBooking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.slot,
    required this.planId,
    required this.status,
    required this.createdAt,
    this.sessionLink,
    this.paidAt,
    this.cancelledAt,
  });

  factory SessionBooking.fromJson(Map<String, dynamic> json) => SessionBooking(
    id: json['id'] as String,
    userId: json['userId'] as String,
    userName: json['userName'] as String,
    userEmail: json['userEmail'] as String,
    slot: TimeSlot.fromJson(json['slot'] as Map<String, dynamic>),
    planId: json['planId'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    sessionLink: json['sessionLink'] as String?,
    paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt'] as String) : null,
    cancelledAt: json['cancelledAt'] != null ? DateTime.parse(json['cancelledAt'] as String) : null,
  );
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final TimeSlot slot;
  final String planId;
  final String status;
  final DateTime createdAt;
  final String? sessionLink;
  final DateTime? paidAt;
  final DateTime? cancelledAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'userName': userName,
    'userEmail': userEmail,
    'slot': slot.toJson(),
    'planId': planId,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'sessionLink': sessionLink,
    'paidAt': paidAt?.toIso8601String(),
    'cancelledAt': cancelledAt?.toIso8601String(),
  };
}

class TimeSlot {
  TimeSlot({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.isBooked = false,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) => TimeSlot(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: DateTime.parse(json['endTime'] as String),
    isBooked: json['isBooked'] as bool? ?? false,
  );
  final String id;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final bool isBooked;

  String get formattedTime =>
      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')} - ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'isBooked': isBooked,
  };
}
