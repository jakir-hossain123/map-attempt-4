import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'map_controller.dart';
import 'location_service.dart';
import 'map_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => MapController(LocationService()),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Map Direction Simulator',
      home: MapPage(),
    );
  }
}