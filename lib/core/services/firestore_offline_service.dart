import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class FirestoreOfflineService {
  FirestoreOfflineService(this._firestore);

  final FirebaseFirestore _firestore;

  Future<bool> get isOnline async {
    try {
      await _firestore.enableNetwork();
      return true;
    } on FirebaseException catch (_) {
      return false;
    }
  }

  Future<void> clearCache() async {
    await _firestore.clearPersistence();
  }

  Future<void> disableNetwork() async {
    await _firestore.disableNetwork();
  }

  Future<void> enableNetwork() async {
    await _firestore.enableNetwork();
  }

  /// 🆕 يُستدعى مرة واحدة في main.dart قبل أي استخدام لـ Firestore
  ///
  /// ⚠️ لازم يكون قبل initDependencies() أو أي استدعاء لـ FirebaseFirestore.instance
  static void configureOfflinePersistence(FirebaseFirestore firestore) {
    try {
      firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: 100 * 1024 * 1024, // 100 MB
      );
      debugPrint('✅ Firestore offline persistence configured');
    } on FirebaseException catch (e) {
      debugPrint('⚠️ Firestore persistence FirebaseException: ${e.code} - ${e.message}');
    } on Object catch (e) {
      debugPrint('⚠️ Firestore persistence error: $e');
    }
  }

  /// 🆕 للـ Web فقط — استخدم settings بدل enablePersistence
  static Future<void> configureWebPersistence(FirebaseFirestore firestore) async {
    try {
      // ✅ FIXED: استخدم settings بدل enablePersistence
      firestore.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: 100 * 1024 * 1024);
      debugPrint('✅ Firestore web persistence configured');
    } on FirebaseException catch (e) {
      debugPrint('⚠️ Firestore web persistence FirebaseException: ${e.code} - ${e.message}');
    } on Object catch (e) {
      debugPrint('⚠️ Firestore web persistence error: $e');
    }
  }
}
