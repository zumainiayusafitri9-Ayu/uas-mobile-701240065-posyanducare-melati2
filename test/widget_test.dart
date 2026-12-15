
import 'package:flutter_test/flutter_test.dart';
import 'package:posyanducare_melati2/main.dart';

void main() {
  testWidgets('PosyanduCare menampilkan dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const PosyanduCareApp(),
    );

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Data Bayi dan Balita'), findsOneWidget);
  });
}
