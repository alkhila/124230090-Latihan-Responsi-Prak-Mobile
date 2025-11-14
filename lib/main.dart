import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/auth_controller.dart';
import 'controllers/anime_controller.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';
import 'models/user_model.dart';

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(UserAdapter());
  }

  await Hive.openBox('users');
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({Key? key}) : super(key: key);

  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Color(0xFFCE5A67);
    final Color darkBgColor = Color.fromARGB(255, 0, 0, 0);
    final Color lightTextColor = Color(0xFFFCF5ED);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => AnimeController()),
      ],
      child: MaterialApp(
        title: 'Anime App',
        theme: ThemeData(
            primarySwatch: Colors.grey,
            primaryColor: primaryColor,
            useMaterial3: true,
            scaffoldBackgroundColor: darkBgColor,
            appBarTheme: AppBarTheme(
                centerTitle: false,
                elevation: 0,
                backgroundColor: darkBgColor,
                iconTheme: IconThemeData(color: lightTextColor),
                titleTextStyle: TextStyle(
                    color: lightTextColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
            textTheme: TextTheme(
              bodyLarge: TextStyle(color: lightTextColor),
              bodyMedium: TextStyle(color: lightTextColor),
              titleLarge: TextStyle(color: lightTextColor),
              titleMedium:
                  TextStyle(color: lightTextColor, fontWeight: FontWeight.bold),
              titleSmall: TextStyle(color: lightTextColor),
            ),
            cardTheme: CardThemeData(
              color: darkBgColor,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              selectedItemColor: primaryColor,
              unselectedItemColor: Colors.grey[400],
              backgroundColor: darkBgColor,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: lightTextColor,
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: primaryColor,
              ),
            ),
            progressIndicatorTheme: ProgressIndicatorThemeData(
              color: primaryColor,
            )),
        navigatorObservers: [routeObserver],
        home: FutureBuilder<SharedPreferences>(
          future: _prefs,
          builder: (context, snapshot) {
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final prefs = snapshot.data!;
            final username = prefs.getString('session_username');
            if (username != null && username.isNotEmpty) {
              return const HomeView();
            } else {
              return const LoginView();
            }
          },
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
