import 'package:flutter/material.dart';
import 'jadwal_view.dart';
import 'mahasiswa_view.dart';
import 'matakuliah_views.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.blueAccent,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                children: [
                  Image.network(
                    'https://uniska-bjm.ac.id/wp-content/uploads/2021/08/logo-uniska-ok-300x300.png',
                    fit: BoxFit.fill,
                    width: 100,
                    height: 90,
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Admin',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.emoji_people_rounded),
              title: const Text('Mahasiswa'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.push(
                  MaterialPageRoute(builder: (context) => MahasiswaView()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.verified_user_sharp),
              title: const Text('Mata Kuliah'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.push(
                  MaterialPageRoute(builder: (context) => const MatakuliahView()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Jadwal Kuliah'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.push(
                  MaterialPageRoute(builder: (context) => const JadwalPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: const Center(
        child: Text(
          'SELAMAT DATANG MAHASISWA',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}