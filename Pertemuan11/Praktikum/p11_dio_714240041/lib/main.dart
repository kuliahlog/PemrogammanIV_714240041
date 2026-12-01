import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'home_page.dart';

void main() {
  tz.initializeTimeZones();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'REST API (DIO)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.cyan, useMaterial3: false),
      home: const HomePage(),
    );
  }
}
