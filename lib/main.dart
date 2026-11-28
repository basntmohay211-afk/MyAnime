import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'router.dart';
import 'services/auth_service.dart';
import 'services/favourites_service.dart';

Future<void> main() async {
  // Needed before using any plugin before runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Load the saved data once, so the router can check it right away.
  final prefs = await SharedPreferences.getInstance();
  AuthService.init(prefs);
  FavouritesService.init(prefs);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MyAnime',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      routerConfig: router,
    );
  }
}
