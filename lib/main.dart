// ملف: main.dart
// وصف: تطبيق سبحة إلكترونية بسيط بملف واحد (Flutter)
// يعمل على Android و Web. مصمّم لتشغيله في Visual Studio Code.
// سلوك الزر: عند كل ضغطة يزيد العداد، وعند الوصول إلى 33 ينتقل تلقائياً إلى الذكر التالي
// التتابع: "سبحان الله" -> "الحمد لله" -> "الله أكبر" -> ثم يعود.
// تعليمات سريعة للتشغيل:
// 1) تأكد من تثبيت Flutter وتهيئة Android SDK و/أو دعم الويب.
// 2) افتح المجلد في VS Code.
// 3) شغّل: "flutter run -d chrome" (للوِب) أو "flutter run" لاختيار جهاز Android.


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TasbihApp());
}

class TasbihApp extends StatelessWidget {
  const TasbihApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سبحة إلكترونية',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
      ),
      home: const TasbihHome(),
    );
  }
}

class TasbihHome extends StatefulWidget {
  const TasbihHome({super.key});

  @override
  State<TasbihHome> createState() => _TasbihHomeState();
}

class _TasbihHomeState extends State<TasbihHome> {
  final List<String> _phrases = ['سبحان الله', 'الحمد لله', 'الله أكبر'];
  int _phraseIndex = 0; // مؤشر الذكر الحالي
  int _count = 0; // عداد الضغطات (من 0 إلى 33)

  void _increment() {
    setState(() {
      _count += 1;
      // هزّة/اهتزاز قصير على أندرويد (إن وُجد)، و/أو هابتيك
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}

      if (_count >= 33) {
        // عند الوصول إلى 33، عدّاد يرجع للصفر والانتقال للذكر التالي
        _count = 0;
        _phraseIndex = (_phraseIndex + 1) % _phrases.length;
        // تأثير هابتيك أقوى عند تبديل الذكر
        try {
          HapticFeedback.mediumImpact();
        } catch (_) {}
      }
    });
  }

  void _resetAll() {
    setState(() {
      _count = 0;
      _phraseIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final phrase = _phrases[_phraseIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('سبحة إلكترونية'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // عرض الذكر الحالي
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 18.0),
                child: Column(
                  children: [
                    Text(
                      phrase,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'العدد: $_count / 33',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // الزر الكبير الوحيد
              GestureDetector(
                onTap: _increment,
                onLongPress: _resetAll, // ضغط طويل لإعادة التعيين الكاملة
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 220, minHeight: 220),
                  child: ElevatedButton(
                    onPressed: _increment,
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(24),
                      elevation: 6,
                      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.fingerprint, size: 56),
                        SizedBox(height: 8),
                        Text('اضغط للعد', textDirection: TextDirection.rtl),
                        SizedBox(height: 2),
                        Text('(ضغط طويل لإعادة)', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // أزرار ثانوية بسيطة (اختيارية)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        // الانتقال إلى الذكر السابق
                        _phraseIndex = (_phraseIndex - 1) % _phrases.length;
                        if (_phraseIndex < 0) _phraseIndex += _phrases.length;
                        _count = 0;
                      });
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('الذكر السابق'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        // الانتقال إلى الذكر التالي
                        _phraseIndex = (_phraseIndex + 1) % _phrases.length;
                        _count = 0;
                      });
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('الذكر التالي'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}