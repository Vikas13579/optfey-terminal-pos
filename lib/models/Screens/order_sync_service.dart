import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';

class OrderSyncService {
  static StreamSubscription? _subscription;

  static void startListening() {
    _subscription = Connectivity()
        .onConnectivityChanged
        .listen((result) async {
      if (result != ConnectivityResult.none) {
        await _syncPendingOrders();
      }
    });
  }

  static Future<void> _syncPendingOrders() async {
    final box = Hive.box('ordersBox');

    for (var key in box.keys) {
      final order = Map<String, dynamic>.from(box.get(key));

      if (order['syncStatus'] == 'PENDING') {
        // ⏳ simulate server API call
        await Future.delayed(const Duration(seconds: 1));

        order['syncStatus'] = 'SYNCED';
        order['syncedAt'] = DateTime.now().toIso8601String();

        box.put(key, order);

        print("✅ Order ${order['orderId']} synced");
      }
    }
  }

  static void dispose() {
    _subscription?.cancel();
  }
}
