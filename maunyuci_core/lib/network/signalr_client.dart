import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../constants/api_constants.dart';
import '../storage/secure_storage_helper.dart';

class SignalRClient {
  final Future<String?> Function() _tokenProvider;

  HubConnection? _hubConnection;
  final Set<String> _joinedOrderGroups = <String>{};
  final Set<String> _joinedStoreGroups = <String>{};
  bool _isManuallyStopped = false;

  SignalRClient({Future<String?> Function()? tokenProvider})
      : _tokenProvider = tokenProvider ?? SecureStorageHelper.getToken;

  HubConnection? get hubConnection => _hubConnection;

  bool get isConnected =>
      _hubConnection?.state == HubConnectionState.Connected;

  void initConnection() {
    _isManuallyStopped = false;

    final connection = HubConnectionBuilder()
        .withUrl(
          ApiConstants.signalRHubUrl,
          options: HttpConnectionOptions(
            accessTokenFactory: () async => (await _tokenProvider()) ?? '',
          ),
        )
        .withAutomaticReconnect()
        .build();

    connection.onclose(({error}) {
      debugPrint("SignalR Connection Closed: $error");
    });

    connection.onreconnecting(({error}) {
      debugPrint("SignalR Reconnecting: $error");
    });

    connection.onreconnected(({connectionId}) {
      debugPrint("SignalR Reconnected: $connectionId");
      _rejoinGroups();
    });

    _hubConnection = connection;
  }

  Future<void> _rejoinGroups() async {
    if (_isManuallyStopped) return;
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      await stopConnection();
      return;
    }

    for (final storeId in List<String>.from(_joinedStoreGroups)) {
      try {
        await joinStoreGroup(storeId);
      } catch (e) {
        debugPrint("Failed to rejoin store group $storeId: $e");
      }
    }

    for (final orderId in List<String>.from(_joinedOrderGroups)) {
      try {
        await joinOrderGroup(orderId);
      } catch (e) {
        debugPrint("Failed to rejoin order group $orderId: $e");
      }
    }
  }

  Future<void> startConnection() async {
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      debugPrint("SignalR startConnection skipped: JWT token tidak tersedia.");
      return;
    }

    if (_hubConnection == null) {
      initConnection();
    }

    final connection = _hubConnection!;
    if (connection.state == HubConnectionState.Disconnected) {
      _isManuallyStopped = false;
      try {
        await connection.start();
        debugPrint("SignalR Connected!");
      } catch (e) {
        debugPrint("Error connecting to SignalR: $e");
      }
    }
  }

  /// Hentikan koneksi SignalR dengan aman (misal saat logout / ganti akun / dispose).
  Future<void> stopConnection() async {
    _isManuallyStopped = true;
    _joinedOrderGroups.clear();
    _joinedStoreGroups.clear();

    final connection = _hubConnection;
    if (connection == null) return;

    try {
      connection.off("DashboardUpdated");
      connection.off("ReceiveNotification");
      if (connection.state != HubConnectionState.Disconnected) {
        await connection.stop();
        debugPrint("SignalR Disconnected!");
      }
    } catch (e) {
      debugPrint("Error stopping SignalR: $e");
    } finally {
      _hubConnection = null;
    }
  }

  /// Bangun ulang koneksi SignalR dengan JWT token terbaru (misal setelah login ulang / ganti akun).
  Future<void> reconnect() async {
    await stopConnection();
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      debugPrint("SignalR reconnect skipped: JWT token tidak tersedia.");
      return;
    }
    initConnection();
    await startConnection();
  }

  // Fungsi untuk gabung ke grup order tertentu (dipanggil saat buka detail order)
  Future<void> joinOrderGroup(String orderId) async {
    final connection = _hubConnection;
    if (connection != null && connection.state == HubConnectionState.Connected) {
      try {
        await connection.invoke("JoinOrderGroup", args: [orderId]);
        _joinedOrderGroups.add(orderId);
        debugPrint("Joined Order Group: $orderId");
      } catch (e) {
        debugPrint("Error joining order group $orderId: $e");
      }
    }
  }

  // Fungsi untuk keluar grup order agar hemat baterai/memori
  Future<void> leaveOrderGroup(String orderId) async {
    _joinedOrderGroups.remove(orderId);
    final connection = _hubConnection;
    if (connection != null && connection.state == HubConnectionState.Connected) {
      try {
        await connection.invoke("LeaveOrderGroup", args: [orderId]);
        debugPrint("Left Order Group: $orderId");
      } catch (e) {
        debugPrint("Error leaving order group $orderId: $e");
      }
    }
  }

  // Fungsi untuk mengirim update lokasi driver secara real-time untuk order tertentu
  Future<void> sendLocationUpdate(
    String orderId,
    double latitude,
    double longitude,
  ) async {
    final connection = _hubConnection;
    if (connection != null && connection.state == HubConnectionState.Connected) {
      try {
        await connection.invoke(
          "SendLocationUpdate",
          args: [orderId, latitude, longitude],
        );
      } catch (e) {
        debugPrint("Error sending location update for $orderId: $e");
      }
    }
  }

  // Fungsi untuk gabung ke grup toko (dipanggil saat di dashboard kasir)
  Future<void> joinStoreGroup(String storeId) async {
    final connection = _hubConnection;
    if (connection != null && connection.state == HubConnectionState.Connected) {
      try {
        await connection.invoke("JoinStoreGroup", args: [storeId]);
        _joinedStoreGroups.add(storeId);
        debugPrint("Joined Store Group: $storeId");
      } catch (e) {
        debugPrint("Error joining store group $storeId: $e");
      }
    }
  }

  // Fungsi untuk keluar grup toko
  Future<void> leaveStoreGroup(String storeId) async {
    _joinedStoreGroups.remove(storeId);
    final connection = _hubConnection;
    if (connection != null && connection.state == HubConnectionState.Connected) {
      try {
        await connection.invoke("LeaveStoreGroup", args: [storeId]);
        debugPrint("Left Store Group: $storeId");
      } catch (e) {
        debugPrint("Error leaving store group $storeId: $e");
      }
    }
  }

  // Listen event DashboardUpdated
  void listenToDashboardUpdates(Function callback) {
    final connection = _hubConnection;
    if (connection == null) return;
    connection.off("DashboardUpdated");
    connection.on("DashboardUpdated", (arguments) {
      debugPrint("SignalR Event Received: DashboardUpdated");
      callback();
    });
  }

  // Menghapus listener
  void stopListeningToDashboardUpdates() {
    _hubConnection?.off("DashboardUpdated");
  }

  // Listen event ReceiveNotification
  void listenToNotifications(Function(List<Object?>?) callback) {
    final connection = _hubConnection;
    if (connection == null) return;
    connection.off("ReceiveNotification");
    connection.on("ReceiveNotification", (arguments) {
      debugPrint("SignalR Event Received: ReceiveNotification");
      callback(arguments);
    });
  }

  // Menghapus listener notifikasi
  void stopListeningToNotifications() {
    _hubConnection?.off("ReceiveNotification");
  }
}