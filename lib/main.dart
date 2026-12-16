import 'package:flutter/material.dart';
import 'package:flutter_learning/providers/slider_provider.dart';
import 'package:flutter_learning/screens/home_search_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // home: HomeScreen(),
      home: HomeSearchScreen(),
    );
  }
}
