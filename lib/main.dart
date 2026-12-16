import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import 'data/datasources/sqflite_simulasi_datasource.dart';
import 'data/repositories/simulasi_repository_impl.dart';
import 'viewmodels/simulasi_viewmodel.dart';
import 'views/simulasi_scope.dart';
import 'views/screens/home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi SQLite khusus Windows dan Linux.
  if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final simulasiViewModel = SimulasiViewModel(
    repository: SimulasiRepositoryImpl(SqfliteSimulasiDatasource()),
  );

  runApp(MyApp(viewModel: simulasiViewModel));

  // Memuat data setelah aplikasi dijalankan.
  await simulasiViewModel.ambilSemuaSimulasi();
}

class MyApp extends StatelessWidget {
  final SimulasiViewModel viewModel;

  const MyApp({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mampu Beli Rumah',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B4D)),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
      ),

      // Scope diletakkan langsung pada halaman utama.
      home: SimulasiScope(viewModel: viewModel, child: const HomeView()),
    );
  }
}
