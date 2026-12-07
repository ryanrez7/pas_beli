import 'package:flutter/material.dart';

import 'data/repositories/fake_simulasi_repository.dart';
import 'viewmodels/simulasi_viewmodel.dart';

void main() {
  final simulasiViewModel = SimulasiViewModel(
    repository: FakeSimulasiRepository(),
  )..ambilSemuaSimulasi();

  runApp(SimulasiScope(viewModel: simulasiViewModel, child: const MyApp()));
}

class SimulasiScope extends InheritedNotifier<SimulasiViewModel> {
  const SimulasiScope({
    required SimulasiViewModel viewModel,
    required Widget child,
    Key? key,
  }) : super(notifier: viewModel, child: child, key: key);

  static SimulasiViewModel? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SimulasiScope>()
        ?.notifier;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mampu Beli',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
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
