import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class InjectableModule {
  @lazySingleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;

  @lazySingleton
  FirebaseFunctions get functions => FirebaseFunctions.instance;

  @lazySingleton
  InAppPurchase get inAppPurchase => InAppPurchase.instance;

  @lazySingleton
  MobileAds get mobileAds => MobileAds.instance;

  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  // ❌ تمت إزالة FirebaseFirestore من هنا
  // الـ FirebaseFirestore.instance هيُدار في main.dart مباشرة
  // عشان نضمن إن settings بتُحط قبل أي استخدام

  @lazySingleton
  FirebaseStorage get storage => FirebaseStorage.instance;
}
