import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';
import 'login_register_page.dart';
import 'home_page.dart';
import 'firebase_options.dart'; // 1. Wajib import ini agar konfigurasi terbaca

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Tambahkan 'options' agar Flutter tahu project Firebase mana yang dipakai
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Portal Berita',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // Pengecekan Status Login
      home: StreamBuilder(
        stream: AuthService().user,
        builder: (context, snapshot) {
          // Cek koneksi ke stream
          if (snapshot.connectionState == ConnectionState.active) {
            // Jika user ada (sudah login) -> Ke Home
            if (snapshot.hasData) {
              return const HomePage();
            }
            // Jika user tidak ada -> Ke Login
            return const LoginRegisterPage();
          }

          // Loading saat inisialisasi awal
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
