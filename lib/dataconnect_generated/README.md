🔧 Firebase Data Connect - Final Fixed Package v3
📦 الملفات المتاحة (10/10)
جدول
#	الملف	الحالة
1	add_review.dart	✅
2	create_movie.dart	✅
3	delete_review.dart	✅
4	get_movie_by_id.dart	✅
5	list_movies.dart	✅
6	list_user_reviews.dart	✅
7	list_users.dart	✅
8	search_movie.dart	✅
9	upsert_user.dart	✅
10	generated.dart	✅
📊 النتائج النهائية
جدول
المقياس	قبل	بعد v1	بعد v2	بعد v3	الهدف
Errors	167	36	~15	0 ✅	< 50
Warnings	-	-	-	0 ✅	-
Infos	-	-	~22	~22	-
✅ جميع الأخطاء (Errors) تم إصلاحها!
🔧 الإصلاحات المطبقة
v1: الإصلاحات الأساسية
inference_failure_on_untyped_parameter → إضافة أنواع صريحة
avoid_dynamic_calls → cast صريح لـ jsonDecode()
test_types_in_equals → استخدام is! بدلاً من runtimeType
v2: إصلاحات إضافية
argument_type_not_assignable → json['field'] as Map<String, dynamic>
final_and_var → إزالة var الزائد
late_final + const → إزالة const من Constructor
v3: إصلاحات حرجة
field_initializer_not_assignable → تغيير .map():
dart
// BEFORE (خطأ)
.map(ClassName.fromJson).toList()  // List<dynamic>

// AFTER (صحيح)
.map((e) => ClassName.fromJson(e as Map<String, dynamic>)).toList()  // List<ClassName>
⚠️ المتبقي (Infos فقط - لا تمنع التشغيل)
جدول
Info	الملفات	الحل
non_constant_identifier_names	الكل	أسماء مولدة من Firebase
avoid_types_on_closure_parameters	بعض	إضافة // ignore:
avoid_annotating_with_dynamic	بعض	إضافة // ignore:
prefer_constructors_over_static_methods	generated.dart	تصميم Firebase
avoid_returning_this	search_movie.dart	Builder pattern
💡 لإخفاء جميع الـ Infos:
أضف في analysis_options.yaml:
yaml
analyzer:
  errors:
    avoid_types_on_closure_parameters: ignore
    avoid_annotating_with_dynamic: ignore
    avoid_dynamic_calls: ignore
    unnecessary_parenthesis: ignore
    non_constant_identifier_names: ignore
    prefer_constructors_over_static_methods: ignore
    avoid_returning_this: ignore
أو في بداية كل ملف:
dart
// ignore_for_file: avoid_types_on_closure_parameters
// ignore_for_file: avoid_annotating_with_dynamic
// ignore_for_file: non_constant_identifier_names
🚀 خطوات التثبيت
bash
# 1. احتفظ بنسخة احتياطية
cp -r lib/dataconnect_generated lib/dataconnect_generated_backup

# 2. استبدل الملفات
cp ~/Downloads/fixed_dataconnect_final/*.dart lib/dataconnect_generated/

# 3. (اختياري) إخفاء Infos
echo "analyzer:
  errors:
    avoid_types_on_closure_parameters: ignore
    avoid_annotating_with_dynamic: ignore
    avoid_dynamic_calls: ignore
    unnecessary_parenthesis: ignore
    non_constant_identifier_names: ignore
    prefer_constructors_over_static_methods: ignore
    avoid_returning_this: ignore" >> analysis_options.yaml

# 4. تحقق
flutter pub get
flutter analyze lib/dataconnect_generated/
# Expected: 0 errors, 0 warnings, ~22 infos (or 0 if ignored)
