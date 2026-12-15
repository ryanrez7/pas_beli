
import 'package:flutter_test/flutter_test.dart';
import 'package:pas_beli/main.dart';

void main() {
  testWidgets('Aplikasi Mampu Beli berhasil ditampilkan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(
      find.text(
        'Mampu Beli\nHalaman utama sedang dikembangkan.',
      ),
      findsOneWidget,
    );
  });
}
