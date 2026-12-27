import 'package:flutter_test/flutter_test.dart';
import 'package:maunyuci_core/maunyuci_core.dart';

void main() {
  group('ApiClient.handleErrorMessage', () {
    test('null menghasilkan pesan umum', () {
      expect(
        ApiClient.handleErrorMessage(null),
        'Terjadi kesalahan. Silakan coba lagi.',
      );
    });

    test('string diteruskan apa adanya', () {
      expect(ApiClient.handleErrorMessage('Server sibuk'), 'Server sibuk');
    });

    test('message pada map diutamakan', () {
      expect(
        ApiClient.handleErrorMessage({'message': 'Token tidak valid'}),
        'Token tidak valid',
      );
    });

    test('list errors digabung dengan newline', () {
      expect(
        ApiClient.handleErrorMessage({
          'errors': ['Nama wajib diisi', 'Nomor HP wajib diisi'],
        }),
        'Nama wajib diisi\nNomor HP wajib diisi',
      );
    });

    test('map errors mengambil nilai pertama', () {
      expect(
        ApiClient.handleErrorMessage({
          'errors': {'phone': 'Format nomor HP salah'},
        }),
        'Format nomor HP salah',
      );
    });

    test('pesan teknis disamarkan', () {
      final result = ApiClient.handleErrorMessage({
        'message': 'SqlException: connection failed',
      });

      expect(result, contains('kendala pada sistem'));
      expect(result, isNot(contains('SqlException')));
    });
  });

  group('getFullImageUrl', () {
    test('null/kosong menghasilkan string kosong', () {
      expect(getFullImageUrl(null), '');
      expect(getFullImageUrl('   '), '');
    });

    test('URL absolut tidak diubah', () {
      expect(
        getFullImageUrl('https://cdn.example.com/a.png'),
        'https://cdn.example.com/a.png',
      );
      expect(
        getFullImageUrl('http://cdn.example.com/a.png'),
        'http://cdn.example.com/a.png',
      );
    });

    test('path relatif memakai host tanpa segmen /api/', () {
      expect(
        getFullImageUrl('/uploads/a.png'),
        'https://api.beyondtalentservice.id/uploads/a.png',
      );
      expect(
        getFullImageUrl('uploads/a.png'),
        'https://api.beyondtalentservice.id/uploads/a.png',
      );
    });
  });

  group('ApiConstants environment', () {
    test('default adalah production', () {
      expect(ApiConstants.appEnv, 'prod');
      expect(ApiConstants.isDev, isFalse);
      expect(ApiConstants.baseUrl, 'https://api.beyondtalentservice.id/api/');
      expect(
        ApiConstants.signalRHubUrl,
        'https://api.beyondtalentservice.id/orderHub',
      );
      expect(
        ApiConstants.cloudflareCatalogIconUrl,
        'https://cdn.beyondtalentservice.id/catalog-icons/',
      );
    });
  });
}
