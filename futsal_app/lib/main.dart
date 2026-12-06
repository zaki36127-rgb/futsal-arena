import 'package:flutter/material.dart';
import 'crud_page.dart';
import 'resources.dart';
import 'theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Futsal Arena',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int idx = 2; // buka tab Pemesanan dulu

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ValueKey: halaman dibuat ulang tiap ganti tab, jadi data selalu segar
      body: CrudPage(resources[idx], key: ValueKey(idx)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.stadium), label: 'Lapangan'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Pelanggan'),
          NavigationDestination(icon: Icon(Icons.event_available), label: 'Pemesanan'),
        ],
      ),
    );
  }
}
