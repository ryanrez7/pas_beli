import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/fake_simulasi_repository.dart';
import 'viewmodels/simulasi_viewmodel.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SimulasiViewModel(
        repository: FakeSimulasiRepository(),
      )..ambilSemuaSimulasi(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mampu Beli',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'Mampu Beli\nHalaman utama sedang dikembangkan.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
