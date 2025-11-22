import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // المتحكمات في الحقول
  TextEditingController field1 = TextEditingController();
  TextEditingController field2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TextField Example")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: field1,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "الحقل الأول",
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: field2,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "الحقل الثاني",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                // نقل النص من الأول للثاني
                setState(() {
                  field2.text = field1.text;
                });
              },
              child: const Text("نسخ النص للحقل الثاني"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                // الانتقال مع تمرير البيانات
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SecondPage(
                      value: field1.text,   // تمرير النص
                    ),
                  ),
                );
              },
              child: const Text("انتقال وتمرير المتغير"),
            ),
          ],
        ),
      ),
    );
  }
}


class SecondPage extends StatelessWidget {
  final String value;

  const SecondPage({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Second Page")),
      body: Center(
        child: Text(
          "القيمة المرسلة هي: $value",
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}



