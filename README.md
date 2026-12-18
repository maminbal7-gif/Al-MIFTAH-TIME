# Al-Meeqa Starter Bundle (Flutter + Supabase + Privacy Policy)

یہ بنڈل پچھلی گفتگو میں تیار ہونے والی تمام فائلوں کو ایک جگہ اکٹھا کرتا ہے تاکہ آپ اپنا پروجیکٹ فوراً شروع کر سکیں:

1. `flutter_app/pubspec.yaml` — ضروری پیکجز
2. `flutter_app/lib/main.dart` — بنیادی ایپ اور RTL نیویگیشن
3. `flutter_app/lib/features/prayer_times/domain/prayer_time_model.dart`
4. `flutter_app/lib/features/prayer_times/data/prayer_repository.dart`
5. `flutter_app/lib/features/mosques/domain/mosque_model.dart`
6. `flutter_app/lib/features/trackers/domain/prayer_log_model.dart`
7. `flutter_app/lib/features/trackers/presentation/trackers_screen.dart`
8. `flutter_app/lib/core/db/app_database.dart` — Drift لوکل ڈیٹا بیس اور سنک کیو
9. `flutter_app/lib/core/notifications/adhan_notification_service.dart` — اذان لوکل نوٹیفکیشنز
10. `flutter_app/lib/core/sync/sync_queue_service.dart` — آف لائن سنک کلائنٹ
11. `backend/supabase_schema.sql` — PostgreSQL اسکیما اور بنیادی ڈھانچہ
12. `web/privacy-policy.html` — دو لسانی (اردو/انگریزی) پرائیویسی پالیسی صفحہ
13. `docs/store_review_notes.txt` — App Store / Google Play ریویو نوٹس کا مسودہ

## فوری آغاز (Quick Start)
```bash
cd flutter_app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```
