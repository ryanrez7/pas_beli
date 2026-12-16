import 'package:flutter/material.dart';

import '../viewmodels/simulasi_viewmodel.dart';

class SimulasiScope extends InheritedNotifier<SimulasiViewModel> {
  const SimulasiScope({
    required SimulasiViewModel viewModel,
    required super.child,
    super.key,
  }) : super(notifier: viewModel);

  static SimulasiViewModel? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SimulasiScope>()
        ?.notifier;
  }
}
