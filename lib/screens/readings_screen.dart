// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../services/sensor_monitor.dart';
// import '../widgets/reading_card.dart';

// class ReadingsScreen extends StatefulWidget {
//   const ReadingsScreen({super.key});

//   @override
//   State<ReadingsScreen> createState() => _ReadingsScreenState();
// }

// class _ReadingsScreenState extends State<ReadingsScreen> {
//   final SensorMonitor _monitor = SensorMonitor();
//   bool _isLoading = false;
//   String? _errorMessage;

//   Future<void> _fetchSensorData() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       await _monitor.refresh();
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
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

//   String _getReadingValue(String type) {
//     final data = _monitor.latestData.value;
//     if (data == null) return '--';

//     switch (type) {
//       case 'battery':
//         return '${data.battery}%';
//       case 'bin_status':
//         return data.binStatus.toUpperCase();
//       default:
//         return '--';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🎨 Dark theme palette (same as LiveStreamScreen)
//     const Color backgroundDark = Color(0xFF0B0C10);
//     const Color surfaceDark = Color(0xFF1F2833);
//     const Color accentCyan = Color(0xFF66FCF1);
//     const Color accentOrange = Color(0xFFFF9F1C);
//     const Color borderSubtle = Color(0xFF45A29E);
//     const Color textPrimary = Colors.white;
//     const Color textSecondary = Color(0xFFC5C6C7);

//     return Scaffold(
//       backgroundColor: backgroundDark,
//       body: Stack(
//         children: [
//           // Dark gradient header (subtle & modern)
//           Container(
//             height: 220,
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF1B1E2A), Color(0xFF2D3345)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Readings',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .headlineLarge
//                                 ?.copyWith(
//                                   color: textPrimary,
//                                   fontWeight: FontWeight.w600,
//                                   letterSpacing: 1.2,
//                                 ),
//                           ),
//                           const SizedBox(height: 6),
//                           ValueListenableBuilder<DateTime?>(
//                             valueListenable: _monitor.lastSyncTime,
//                             builder: (context, lastSync, _) {
//                               final timeStr = lastSync != null
//                                   ? DateFormat('HH:mm:ss').format(lastSync)
//                                   : 'Never';
//                               return Text(
//                                 'Last updated: $timeStr',
//                                 style: Theme.of(context)
//                                     .textTheme
//                                     .labelLarge
//                                     ?.copyWith(color: textSecondary),
//                               );
//                             },
//                           ),
//                         ],
//                       ),
//                       if (_isLoading)
//                         const SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: CircularProgressIndicator(
//                             color: accentCyan,
//                             strokeWidth: 2,
//                           ),
//                         ),
//                     ],
//                   ),
//                   if (_errorMessage != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 12),
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 8,
//                         ),
//                         decoration: BoxDecoration(
//                           color: surfaceDark,
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(
//                             color: Colors.redAccent.withOpacity(0.6),
//                             width: 0.8,
//                           ),
//                         ),
//                         child: Row(
//                           children: [
//                             const Icon(
//                               Icons.error_outline,
//                               color: Colors.redAccent,
//                               size: 20,
//                             ),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: Text(
//                                 _errorMessage!,
//                                 style: const TextStyle(
//                                   color: Colors.redAccent,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   const SizedBox(height: 20),
//                   Expanded(
//                     child: ValueListenableBuilder(
//                       valueListenable: _monitor.latestData,
//                       builder: (context, data, _) {
//                         return GridView.count(
//                           crossAxisCount: 2,
//                           mainAxisSpacing: 16,
//                           crossAxisSpacing: 16,
//                           children: [
//                             ReadingCard(
//                               title: 'Bin Status',
//                               value: _getReadingValue('bin_status'),
//                             ),
//                             ReadingCard(
//                               title: 'Battery',
//                               value: _getReadingValue('battery'),
//                             ),
//                           ],
//                         );
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: _fetchSensorData,
//                       icon: const Icon(Icons.refresh),
//                       label: const Text('Refresh Data'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: accentCyan,
//                         foregroundColor: Colors.black,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         elevation: 0,
//                         shadowColor: accentCyan.withOpacity(0.4),
//                       ).copyWith(
//                         overlayColor: WidgetStateProperty.resolveWith<Color?>(
//                           (states) => states.contains(WidgetState.pressed)
//                               ? accentCyan.withOpacity(0.2)
//                               : null,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
