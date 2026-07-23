import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:grammar_qa_app/app.dart';
import 'package:grammar_qa_app/core/services/firestore_offline_service.dart';
import 'package:grammar_qa_app/core/services/localization_service.dart';
import 'package:grammar_qa_app/firebase_options.dart';
import 'package:grammar_qa_app/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Environment ──
  try {
    await dotenv.load();
  } on Object catch (e) {
    debugPrint('Env: $e');
  }

  // ── Orientation ──
  try {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  } on Object catch (_) {}

  // ── Firebase ──
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } on Object catch (e) {
    debugPrint('Firebase: $e');
  }

  // Firestore Offline Persistence
  try {
    if (kIsWeb) {
      await FirestoreOfflineService.configureWebPersistence(FirebaseFirestore.instance);
    } else {
      FirestoreOfflineService.configureOfflinePersistence(FirebaseFirestore.instance);
    }
  } on Object catch (e) {
    debugPrint('Firestore Persistence: $e');
  }

  // ── Dependency Injection ──
  try {
    await initDependencies();
  } on Object catch (e) {
    debugPrint('Injection: $e');
  }

  // ── Initialize LocalizationService ──
  try {
    final localizationService = getIt<LocalizationService>();
    await localizationService.initialize();
    LocalizationService.instance = localizationService;
  } on Object catch (e) {
    debugPrint('Localization: $e');
  }

  runApp(const GrammarQAApp());
}
