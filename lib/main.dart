import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/auth_controller.dart';
import 'controllers/anime_controller.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('users'); // store user objects (simple)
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
        ),
        home: FutureBuilder<SharedPreferences>(
          future: _prefs,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return CircularProgressIndicator();
            final prefs = snapshot.data!;
            final username = prefs.getString('session_username');
            if (username != null && username.isNotEmpty) {
              return HomeView();
            } else {
              return LoginView();
            }
          },
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
