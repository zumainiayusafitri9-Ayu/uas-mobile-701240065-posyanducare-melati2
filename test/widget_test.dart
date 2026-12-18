
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:posyanducare_melati2/main.dart';

import 'package:posyanducare_melati2/providers/anak_provider.dart';
import 'package:posyanducare_melati2/providers/pemeriksaan_provider.dart';
import 'package:posyanducare_melati2/providers/kegiatan_provider.dart';
import 'package:posyanducare_melati2/providers/kader_provider.dart';
import 'package:posyanducare_melati2/providers/auth_provider.dart';

void main() {
  testWidgets(
    'PosyanduCare berhasil menampilkan aplikasi',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => AnakProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => PemeriksaanProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => KegiatanProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => KaderProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => AuthProvider(),
            ),
          ],
          child: const PosyanduCareApp(),
        ),
      );

      await tester.pump();

      expect(find.byType(PosyanduCareApp), findsOneWidget);
    },
  );
}
