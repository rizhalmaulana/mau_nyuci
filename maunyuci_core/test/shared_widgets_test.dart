import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maunyuci_core/ui/custom_confirm_modal.dart';
import 'package:maunyuci_core/ui/custom_text_field.dart';
import 'package:maunyuci_core/ui/responsive_helper.dart';

void main() {
  setUpAll(() {
    // Test tidak boleh mengunduh font dari jaringan.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      home: Builder(
        builder: (context) {
          R.init(context);
          return Scaffold(body: child);
        },
      ),
    );
  }

  group('CustomTextField', () {
    testWidgets('menampilkan field, error, dan ikon error', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        wrap(
          CustomTextField(
            label: 'Nomor HP',
            isRequired: true,
            hintText: 'Masukkan nomor HP',
            controller: controller,
            errorText: 'Nomor HP wajib diisi',
          ),
        ),
      );

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Nomor HP wajib diisi'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
    });

    testWidgets('menampilkan helper text saat tidak ada error', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        wrap(
          CustomTextField(
            label: 'Email',
            hintText: 'nama@email.com',
            controller: controller,
            helperText: 'Gunakan email aktif',
          ),
        ),
      );

      expect(find.text('Gunakan email aktif'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsNothing);
    });
  });

  group('CustomConfirmModal', () {
    testWidgets('menampilkan isi dan memanggil onConfirm', (tester) async {
      var confirmed = false;

      await tester.pumpWidget(
        wrap(
          CustomConfirmModal(
            title: 'Batalkan Pesanan',
            message: 'Yakin ingin membatalkan pesanan ini?',
            textConfirm: 'Ya, Batalkan',
            textCancel: 'Kembali',
            onConfirm: () => confirmed = true,
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Batalkan Pesanan'), findsOneWidget);
      expect(find.text('Yakin ingin membatalkan pesanan ini?'), findsOneWidget);
      expect(find.text('Kembali'), findsOneWidget);

      await tester.tap(find.text('Ya, Batalkan'));
      expect(confirmed, isTrue);
    });
  });
}
