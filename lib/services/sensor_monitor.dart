// import 'dart:async';
// import 'package:flutter/foundation.dart';
// import '../models/sensor_data.dart';
// import 'api_service.dart';
// import 'notification_service.dart';

// class SensorMonitor {
//   static final SensorMonitor _instance = SensorMonitor._internal();
//   factory SensorMonitor() => _instance;
//   SensorMonitor._internal();


//   final ValueNotifier<SensorData?> latestData = ValueNotifier<SensorData?>(null);
//   final ValueNotifier<DateTime?> lastSyncTime = ValueNotifier<DateTime?>(null);

//   Timer? _timer;

//   // State tracking for alerts
//   String _lastBinStatus = 'not full';
//   int _lastBattery = 100;

//   void start() {
//     if (_timer != null) {
//       print('SensorMonitor already running');
//       return;
//     }

//     print('Starting Global SensorMonitor...');
//     // Initial fetch
//     refresh();

//     // Periodic poll every 5 seconds
//     _timer = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
//   }

//   Future<void> refresh() async {
//     print('SensorMonitor: Polling for latest sensor data...');
//     await _fetchAndCheck();
//   }

//   void stop() {
//     print('Stopping Global SensorMonitor');
//     _timer?.cancel();
//     _timer = null;
//   }

//   Future<void> _fetchAndCheck() async {
//     // API call removed
//   }



//   void _showAlert({required String title, required String body}) {
//     NotificationService().showLocalNotification(title: title, body: body);
//   }
// }
