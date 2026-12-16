import 'package:flutter_test/flutter_test.dart';
import 'package:pas_beli/main.dart';
import 'package:pas_beli/viewmodels/simulasi_viewmodel.dart';
import 'package:pas_beli/data/repositories/fake_simulasi_repository.dart';

void main() {
  testWidgets('Aplikasi Mampu Beli berhasil ditampilkan', (
    WidgetTester tester,
  ) async {
    final viewModel = SimulasiViewModel(repository: FakeSimulasiRepository());

    await tester.pumpWidget(MyApp(viewModel: viewModel));

    expect(find.text('MAMPU BELI RUMAH'), findsOneWidget);
    expect(find.text('Halo, calon pemilik rumah!'), findsOneWidget);
    expect(
      find.text('Rencanakan rumah impianmu mulai dari sini.'),
      findsOneWidget,
    );

    viewModel.dispose();
  });
}
