import 'package:flutter_test/flutter_test.dart';
import 'package:maunyuci_core/maunyuci_core.dart';

void main() {
  group('ApiConstants production endpoints', () {
    test('uses HTTPS production baseUrl and signalRHubUrl without trailing slash', () {
      expect(ApiConstants.baseUrl, 'https://api.beyondtalentservice.id/api/');
      expect(
        ApiConstants.signalRHubUrl,
        'https://api.beyondtalentservice.id/orderHub',
      );
      expect(ApiConstants.signalRHubUrl.endsWith('/'), isFalse);
      expect(ApiConstants.logout, 'Auth/logout');
      expect(ApiConstants.logoutAll, 'Auth/logout-all');
      expect(ApiConstants.refreshToken, 'Auth/refresh-token');
    });
  });

  group('SignalRClient auth & lifecycle guards', () {
    test('startConnection skips when JWT token is null or empty', () async {
      final clientNull = SignalRClient(tokenProvider: () async => null);
      await clientNull.startConnection();
      expect(clientNull.hubConnection, isNull);
      expect(clientNull.isConnected, isFalse);

      final clientEmpty = SignalRClient(tokenProvider: () async => '');
      await clientEmpty.startConnection();
      expect(clientEmpty.hubConnection, isNull);
      expect(clientEmpty.isConnected, isFalse);
    });

    test('methods are null-safe before initConnection', () async {
      final client = SignalRClient(tokenProvider: () async => 'jwt-token-123');

      await client.joinOrderGroup('order-1');
      await client.leaveOrderGroup('order-1');
      await client.joinStoreGroup('store-1');
      await client.leaveStoreGroup('store-1');
      await client.sendLocationUpdate('order-1', -6.2, 106.8);
      client.stopListeningToDashboardUpdates();
      client.stopListeningToNotifications();
      await client.stopConnection();

      expect(client.hubConnection, isNull);
      expect(client.isConnected, isFalse);
    });

    test('initConnection builds HubConnection and stopConnection resets state', () async {
      final client = SignalRClient(tokenProvider: () async => 'jwt-token-123');
      client.initConnection();
      expect(client.hubConnection, isNotNull);
      expect(client.isConnected, isFalse);

      await client.stopConnection();
      expect(client.hubConnection, isNull);
      expect(client.isConnected, isFalse);
    });

    test('reconnect stops existing connection and skips if token was cleared', () async {
      String? currentToken = 'jwt-token-user-a';
      final client = SignalRClient(tokenProvider: () async => currentToken);

      client.initConnection();
      expect(client.hubConnection, isNotNull);

      currentToken = null;
      await client.reconnect();
      expect(client.hubConnection, isNull);
      expect(client.isConnected, isFalse);
    });
  });
}
