import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/language_provider.dart';
import 'features/auth/presentation/pages/splash_screen.dart';
import 'core/utils/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize Easy Localization
  await EasyLocalization.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(
    EasyLocalization(
      supportedLocales: AppConstants.supportedLocales,
      path: 'assets/translations',
      fallbackLocale: AppConstants.fallbackLocale,
      child: AviacasaApp(),
    ),
  );
}

class AviacasaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Aviacasa',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: SplashScreen(),
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}

// ==========================
// Страница регистрации / входа
// ==========================
class LoginPage extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Вход / Регистрация")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: emailController, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: passController, decoration: InputDecoration(labelText: "Пароль"), obscureText: true),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainPage()));
              },
              child: Text("Войти"),
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.login),
              label: Text("Войти через Google"),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================
// Главная страница с нижним меню
// ==========================
class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomePage(),
    SearchPage(),
    TicketsPage(),
    ProfilePage(),
    SupportPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: "Главная"),
          BottomNavigationBarItem(icon: const Icon(Icons.search), label: "Поиск"),
          BottomNavigationBarItem(icon: const Icon(Icons.airplane_ticket), label: "Билеты"),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: "Профиль"),
          BottomNavigationBarItem(icon: const Icon(Icons.support_agent), label: "Поддержка"),
        ],
      ),
    );
  }
}

// ==========================
// Главная страница
// ==========================
class HomePage extends StatelessWidget {
  final List<String> popularFlights = [
    'assets/flight1.jpg',
    'assets/flight2.jpg',
    'assets/flight3.jpg',
    'assets/flight4.jpg',
  ];

  final List<Map<String, String>> recommendedTickets = [
    {'from': 'Душанбе', 'to': 'Москва', 'price': '250\$'},
    {'from': 'Ташкент', 'to': 'Дубай', 'price': '180\$'},
    {'from': 'Алматы', 'to': 'Стамбул', 'price': '200\$'},
    {'from': 'Бишкек', 'to': 'Минск', 'price': '150\$'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Главная")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: popularFlights.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        popularFlights[index],
                        width: 300,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            Text("Рекомендуемые билеты", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Column(
              children: recommendedTickets.map((ticket) {
                return TicketCard(
                  from: ticket['from']!,
                  to: ticket['to']!,
                  price: ticket['price']!,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================
// Поиск билетов
// ==========================
class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String from = '';
  String to = '';
  DateTime selectedDate = DateTime.now();
  int passengers = 1;

  List<Map<String, String>> searchResults = [];

  void performSearch() {
    // Имитируем поиск
    searchResults = [
      {'from': from, 'to': to, 'price': '150\$'},
      {'from': from, 'to': to, 'price': '200\$'},
      {'from': from, 'to': to, 'price': '250\$'},
    ];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Поиск билетов")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(labelText: "Откуда"),
              onChanged: (value) => from = value,
            ),
            TextField(
              decoration: InputDecoration(labelText: "Куда"),
              onChanged: (value) => to = value,
            ),
            SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null && picked != selectedDate) {
                      setState(() => selectedDate = picked);
                    }
                  },
                  child: Text("${selectedDate.toLocal().toString().split(' ')[0]}"),
                ),
                SizedBox(width: 20),
                DropdownButton<int>(
                  value: passengers,
                  items: List.generate(10, (index) => index + 1)
                      .map((e) => DropdownMenuItem<int>(value: e, child: Text("$e пассажир(ов)")))
                      .toList(),
                  onChanged: (value) => setState(() => passengers = value!),
                ),
              ],
            ),
            SizedBox(height: 10),
            ElevatedButton(onPressed: performSearch, child: Text("Найти рейсы")),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final ticket = searchResults[index];
                  return TicketCard(
                    from: ticket['from']!,
                    to: ticket['to']!,
                    price: ticket['price']!,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================
// Мои билеты
// ==========================
class TicketsPage extends StatelessWidget {
  final List<Map<String, String>> myTickets = [
    {'from': 'Душанбе', 'to': 'Москва', 'price': '250\$'},
    {'from': 'Алматы', 'to': 'Стамбул', 'price': '200\$'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Мои билеты")),
      body: ListView(
        children: myTickets.map((ticket) => TicketCard(
          from: ticket['from']!,
          to: ticket['to']!,
          price: ticket['price']!,
        )).toList(),
      ),
    );
  }
}

// ==========================
// Профиль
// ==========================
class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Профиль")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 50, backgroundImage: AssetImage('assets/profile.jpg')),
            SizedBox(height: 20),
            Text("Имя пользователя: Азам", style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("Баланс: 250 TJS", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("Адрес доставки билета:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text("г. Душанбе, ул. Рудаки 12", style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            ElevatedButton(onPressed: () {}, child: Text("Настройки")),
            SizedBox(height: 10),
            ElevatedButton(onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SupportPage()));
            }, child: Text("Служба поддержки")),
          ],
        ),
      ),
    );
  }
}

// ==========================
// Чатбот службы поддержки
// ==========================
class SupportPage extends StatefulWidget {
  @override
  _SupportPageState createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];

  void sendMessage(String text) {
    setState(() {
      messages.add({'sender': 'user', 'text': text});
      String reply = "Извините, пока отвечаю только на: 'Как купить билет?', 'Оплата', 'Баланс'";
      if (text.toLowerCase().contains("купить")) reply = "Чтобы купить билет, перейдите в поиск и выберите рейс и дату.";
      if (text.toLowerCase().contains("оплата")) reply = "Оплата через кнопку 'Купить' в выбранном рейсе.";
      if (text.toLowerCase().contains("баланс")) reply = "Баланс отображается в профиле.";
      messages.add({'sender': 'bot', 'text': reply});
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Служба поддержки")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                bool isUser = messages[index]['sender'] == 'user';
                return Container(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(messages[index]['text']!, style: TextStyle(color: isUser ? Colors.white : Colors.black)),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _controller, decoration: InputDecoration(hintText: "Введите сообщение"))),
                IconButton(icon: Icon(Icons.send), onPressed: () {
                  if (_controller.text.trim().isNotEmpty) sendMessage(_controller.text.trim());
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================
// Карточка билета
// ==========================
class TicketCard extends StatelessWidget {
  final String from;
  final String to;
  final String price;
  TicketCard({required this.from, required this.to, required this.price});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("$from → $to", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text("Цена: $price", style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            ]),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Билет куплен!")));
              },
              child: Text("Купить"),
            )
          ],
        ),
      ),
    );
  }
}