import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/auth_controller.dart';
import 'controllers/anime_controller.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';
import 'models/user_model.dart';

// Deklarasi RouteObserver global
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Daftarkan TypeAdapter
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => AnimeController()),
      ],
      child: MaterialApp(
        title: 'Anime App',
        theme: ThemeData(
            primarySwatch: Colors.indigo,
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
                centerTitle: false,
                elevation: 0,
                iconTheme: IconThemeData(color: Colors.black87),
                titleTextStyle: TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.w600))),
        // Daftarkan RouteObserver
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
