# دليل بناء Hayaa وإعداد Supabase

## 1) إعداد مفتاح Supabase الآمن

- افتح مشروع Hayaa في لوحة Supabase.
- من إعدادات المشروع افتح صفحة API Keys.
- انسخ المفتاح العام `anon` أو `publishable` فقط.
- لا تستخدم `service_role` أو `secret` داخل تطبيق الهاتف أو GitHub Actions.

## 2) إضافة المفتاح إلى GitHub

1. افتح مستودع Hayaa في GitHub.
2. ادخل إلى Settings.
3. افتح Secrets and variables ثم Actions.
4. اختر New repository secret.
5. اكتب الاسم بالضبط: `SUPABASE_ANON_KEY`.
6. ألصق المفتاح العام `anon` / `publishable` واحفظه.

## 3) بناء APK

- افتح تبويب Actions في المستودع.
- اختر Build Hayaa APK.
- اضغط Run workflow.
- بعد نجاح العملية، افتح نتيجة التشغيل ونزّل artifact باسم `Hayaa-debug-APK`.

## 4) تنبيه أمني مهم

كانت النسخة الأصلية تضع مفتاح `service_role` داخل تطبيق Flutter. هذا المفتاح بصلاحيات إدارية ولا يجوز أن يبقى في تطبيق الهاتف. اعتبره مكشوفاً وقم بتدويره/إلغائه من لوحة Supabase، ثم راجع سياسات Storage RLS لمجلد `images` بحيث تسمح فقط بالعمليات التي يحتاجها المستخدم المصرح له.

استخدام المفتاح العام وحده لا يمنح صلاحيات الرفع والحذف تلقائياً؛ يجب أن تكون سياسات Storage RLS مضبوطة بشكل صحيح. لا تعالج فشل السياسات بإعادة مفتاح `service_role` إلى التطبيق.

## 5) ملاحظة التحقق

تم فحص بنية ملفات Android وملفات Manifest وأرشيف المصدر. لم يتم تنفيذ `flutter test` أو بناء APK داخل بيئة المراجعة لعدم توفر Flutter SDK فيها. ينفذ GitHub Actions الاختبارات ثم البناء عند تشغيله.
