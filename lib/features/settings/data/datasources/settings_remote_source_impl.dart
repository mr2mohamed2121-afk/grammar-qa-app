import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:grammar_qa_app/core/errors/exceptions.dart';
import 'package:grammar_qa_app/features/settings/data/datasources/settings_remote_source.dart';

class SettingsRemoteSourceImpl implements SettingsRemoteSource {
  SettingsRemoteSourceImpl(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Future<Map<String, dynamic>> loadSettings(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists || doc.data() == null) {
        return {
          'notifications': true,
          'sound': true,
          'darkMode': true,
          'language': 'ar',
        };
      }
      final data = doc.data()!;
      return {
        'notifications': data['notifications'] ?? true,
        'sound': data['sound'] ?? true,
        'darkMode': data['darkMode'] ?? true,
        'language': data['language'] ?? 'ar',
      };
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> saveSettings(String userId, Map<String, dynamic> settings) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...settings,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
