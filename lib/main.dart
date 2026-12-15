import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'views/mahasiswa_view.dart';
import 'views/matakuliah_views.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // GetMaterialApp (bukan MaterialApp) karena memakai GetX
    return GetMaterialApp(
      title: 'App Akademik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: MatakuliahView(),
    );
  }
}