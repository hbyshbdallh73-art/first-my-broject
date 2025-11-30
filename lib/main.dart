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
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const MainPage(),
    const SearchPage(),
    const SettingsPage(),
    const AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "الرئيسية",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: "البحث",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "الإعدادات",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "الحساب",
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////
// 1️⃣ الصفحة الرئيسية
//////////////////////////////////////////

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final TextEditingController text1 = TextEditingController();
  final TextEditingController text2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الصفحة الرئيسية")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: text1,
              decoration: const InputDecoration(
                labelText: "أدخل نص",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: text2,
              decoration: const InputDecoration(
                labelText: "الناتج",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  text2.text = text1.text;
                });
              },
              child: const Text("طباعة النص"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////
// 2️⃣ صفحة البحث – ListView
//////////////////////////////////////////

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    List<String> items = [
      "العنصر الأول",
      "العنصر الثاني",
      "العنصر الثالث",
      "العنصر الرابع",
      "العنصر الخامس",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("صفحة البحث")),

      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.star),
            title: Text(items[index]),
          );
        },
      ),
    );
  }
}

//////////////////////////////////////////
// 3️⃣ صفحة الإعدادات
//////////////////////////////////////////

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الإعدادات")),
      body: const Center(
        child: Text(
          "إعدادات التطبيق",
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}

//////////////////////////////////////////
// 4️⃣ صفحة الحساب
//////////////////////////////////////////

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الحساب")),
      body: const Center(
        child: Text(
          "صفحة الحساب",
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}




