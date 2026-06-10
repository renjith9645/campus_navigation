// import 'package:flutter/material.dart';
// import 'dart:async';

// import '../models/sensor_data.dart';
// import '../services/api_service.dart';
// import '../services/notification_service.dart';
// import '../widgets/reading_card.dart';

// class ReadingsScreen extends StatefulWidget {
//   const ReadingsScreen({super.key});

//   @override
//   State<ReadingsScreen> createState() => _ReadingsScreenState();
// }

// class _ReadingsScreenState extends State<ReadingsScreen> {
//   final ApiService _apiService = ApiService();
//   SensorData? _latestData;
//   Timer? _refreshTimer;
//   bool _isLoading = false;
//   String? _errorMessage;
//   String _lastBinStatus = 'not full';

//   @override
//   void initState() {
//     super.initState();
//     _fetchSensorData();

//     // Auto-refresh every 5 seconds
//     _refreshTimer = Timer.periodic(
//       const Duration(seconds: 5),
//       (_) => _fetchSensorData(),
//     );
//   }

//   @override
//   void dispose() {
//     _refreshTimer?.cancel();
//     super.dispose();
//   }

//   Future<void> _fetchSensorData() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final data = await _apiService.getLatestSensorData();

//       if (mounted) {
//         setState(() {
//           _latestData = data;
//           _isLoading = false;
//         });

//         // Check for bin full alert
//         if (data != null &&
//             data.binStatus == 'full' &&
//             _lastBinStatus != 'full') {
//           _showBinFullAlert();
//         }
//         _lastBinStatus = data?.binStatus ?? 'not full';
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _errorMessage = 'Failed to fetch sensor data';
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   void _showBinFullAlert() {
//     NotificationService().showLocalNotification(
//       title: 'Bin Full Alert!',
//       body: 'The safe bin is full. Please attend to it.',
//     );
//   }

//   String _getReadingValue(String type) {
//     if (_latestData == null) return '--';

//     switch (type) {
//       case 'turbidity':
//         return _latestData!.waterClarity;
//       case 'tds':
//         return '${_latestData!.tds} ppm';
//       case 'ph':
//         return _latestData!.ph.toStringAsFixed(1);
//       case 'bin':
//         return _latestData!.binStatus;
//       default:
//         return '--';
//     }
//   }

//   Color _getStatusColor(String type) {
//     if (_latestData == null) return Colors.grey;

//     switch (type) {
//       case 'turbidity':
//         return _latestData!.waterClarity == 'clear'
//             ? Colors.green
//             : Colors.orange;
//       case 'tds':
//         return _latestData!.waterQuality == 'good' ? Colors.green : Colors.red;
//       case 'ph':
//         return _latestData!.phStatus == 'neutral'
//             ? Colors.green
//             : (_latestData!.phStatus == 'acidic' ? Colors.orange : Colors.red);
//       case 'bin':
//         return _latestData!.binStatus == 'full' ? Colors.red : Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         body: Stack(
//           children: [
//             Container(
//               height: 220,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF0F766E), Color(0xFFFB923C)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//             ),
//             SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Readings',
//                               style: Theme.of(context).textTheme.headlineLarge
//                                   ?.copyWith(color: Colors.white),
//                             ),
//                             const SizedBox(height: 6),
//                             Text(
//                               'Live sensor overview',
//                               style: Theme.of(context).textTheme.labelLarge
//                                   ?.copyWith(color: Colors.white70),
//                             ),
//                           ],
//                         ),
//                         if (_isLoading)
//                           const SizedBox(
//                             width: 24,
//                             height: 24,
//                             child: CircularProgressIndicator(
//                               color: Colors.white,
//                               strokeWidth: 2,
//                             ),
//                           ),
//                       ],
//                     ),
//                     if (_errorMessage != null)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 12),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 8,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Colors.red.shade100,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(
//                                 Icons.error_outline,
//                                 color: Colors.red,
//                                 size: 20,
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   _errorMessage!,
//                                   style: const TextStyle(
//                                     color: Colors.red,
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     const SizedBox(height: 20),
//                     Expanded(
//                       child: GridView.count(
//                         crossAxisCount: 2,
//                         mainAxisSpacing: 16,
//                         crossAxisSpacing: 16,
//                         children: [
//                           ReadingCard(
//                             title: 'Water Clarity',
//                             value: _getReadingValue('turbidity'),
//                           ),
//                           ReadingCard(
//                             title: 'TDS Level',
//                             value: _getReadingValue('tds'),
//                           ),
//                           ReadingCard(
//                             title: 'pH Level',
//                             value: _getReadingValue('ph'),
//                           ),
//                           ReadingCard(
//                             title: 'Bin Status',
//                             value: _getReadingValue('bin'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton.icon(
//                         onPressed: _fetchSensorData,
//                         icon: const Icon(Icons.refresh),
//                         label: const Text('Refresh Data'),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFFFB923C),
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
