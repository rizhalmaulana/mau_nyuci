import 'package:flutter_test/flutter_test.dart';
import 'package:maunyuci_store/app/data/models/store_bank_account_model.dart';

void main() {
  group('StoreBankAccountModel', () {
    test('fromJson membaca seluruh field termasuk qrisImageUrl', () {
      final model = StoreBankAccountModel.fromJson({
        'id': 'acc-1',
        'storeId': 'store-1',
        'bankName': 'BCA',
        'accountNumber': '1234567890',
        'accountHolderName': 'Toko Laundry',
        'qrisImageUrl': 'https://example.com/qris.png',
      });

      expect(model.id, 'acc-1');
      expect(model.storeId, 'store-1');
      expect(model.bankName, 'BCA');
      expect(model.accountNumber, '1234567890');
      expect(model.accountHolderName, 'Toko Laundry');
      expect(model.qrisImageUrl, 'https://example.com/qris.png');
    });

    test('fromJson memakai string kosong untuk field wajib yang tidak ada', () {
      final model = StoreBankAccountModel.fromJson({});

      expect(model.id, '');
      expect(model.storeId, '');
      expect(model.bankName, '');
      expect(model.accountNumber, '');
      expect(model.accountHolderName, '');
      expect(model.qrisImageUrl, isNull);
    });

    test('toJson mengembalikan data yang sama', () {
      final model = StoreBankAccountModel(
        id: 'acc-2',
        storeId: 'store-2',
        bankName: 'Mandiri',
        accountNumber: '9876543210',
        accountHolderName: 'Laundry Bersih',
      );

      expect(model.toJson(), {
        'id': 'acc-2',
        'storeId': 'store-2',
        'bankName': 'Mandiri',
        'accountNumber': '9876543210',
        'accountHolderName': 'Laundry Bersih',
        'qrisImageUrl': null,
      });
    });
  });
}
