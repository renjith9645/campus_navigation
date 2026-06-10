import 'package:aquarobo/screens/rpad.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:async';

import '../services/api_service.dart';
import '../widgets/direction_pad.dart';

class LiveStreamScreen extends StatefulWidget {
  const LiveStreamScreen({super.key});

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  // static const String baseUrl = 'http://192.168.29.105:5000';
  String get videoUrl => "$baseUrl/video_feed";
  Dio dio = Dio();

  late final WebViewController _controller;
  bool _enabled = false;
  bool _isAutoMode = false;
  final ApiService _apiService = ApiService();

  String _lastResponse = '';
  String _detectedObject = "None";
  int _personCount = 0;
  double _confidence = 0;
  Timer? _personTimer;double _distance = 0;
Future<void> _loadDistance() async {
  final distance = await _apiService.getDistance();

  print("DISTANCE = $distance");

  if (mounted) {
    setState(() {
      _distance = distance;
    });
  }
}
 Future<void> _loadPersonStatus() async {
  final result = await _apiService.getPersonStatus();

  print("PERSON = $result");

  if (result != null && mounted) {
    setState(() {
      _detectedObject = result.toString();
    });
  }
}
  Future<void> _sendDirectCommand(String commandChar, String label) async {
    // if (_isProcessingCommand) return;
    // _isProcessingCommand = true;
    // _stopListening();
    setState(() {
      // _statusLine = 'Sending command: $label...';
      // _lastCommand = label;
      // _lastWords = '';
    });

    String botResponse = 'Sorry, could not connect to server.';
    try {
      String ip = baseUrl;
      if (!ip.startsWith('http://') && !ip.startsWith('https://')) {
        ip = 'http://$ip';
      }
      final response = await dio.post(
        '$ip/api/command',
        data: {'command': commandChar},
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('response')) {
          botResponse = data['response'].toString();
        } else if (data is Map && data.containsKey('message')) {
          botResponse = data['message'].toString();
        } else {
          botResponse = 'Command executed successfully.';
        }
      } else {
        botResponse = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      botResponse = 'Unable to reach the server.';
      debugPrint('API Error: $e');
    }

    setState(() {
      // _statusLine = 'Command processed';
      _lastResponse = botResponse;
    });
    // _resetAndResume();
  }

  // void _resetAndResume() {
  //   if (!mounted) return;
  //   setState(() {
  //     _isProcessingCommand = false;
  //     // _statusLine = 'Listening for "hello robo"...';
  //     // _lastWords = '';
  //   });
  //   // _startListening();
  // }

 @override
void initState() {
  super.initState();

  _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.black)
    ..setNavigationDelegate(
      NavigationDelegate(
        onWebResourceError: (WebResourceError error) {
          print('''
WebView Error:
Code: ${error.errorCode}
Description: ${error.description}
Type: ${error.errorType}
''');
        },
      ),
    );

  _personTimer = Timer.periodic(
    const Duration(seconds: 1),
    (_) async {
      await _loadPersonStatus();
      await _loadDistance();
    },
  );

  _loadPersonStatus();
  _loadDistance();

  _reloadStream();
}
  @override
  void dispose() {
    _personTimer?.cancel();
    super.dispose();
  }

  // Future<void> _updateDetection() async {
  //   try {
  //     final objectName = await _apiService.getDetectedObject();
  //     if (mounted) {
  //       setState(() {
  //         _detectedObject = (objectName == null || objectName.isEmpty)
  //             ? 'None'
  //             : objectName;
  //       });
  //     }
  //   } catch (e) {
  //     print('Error polling YOLO endpoint: $e');
  //   }
  // }

  void _reloadStream() {
    final currentUrl = videoUrl;
    print('Attempting to load stream: $currentUrl');

    final uri = Uri.tryParse(currentUrl);
    if (uri == null || !uri.hasScheme) {
      _controller.loadHtmlString('''
        <!DOCTYPE html>
        <html>
          <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
            <style>
              body, html { margin: 0; padding: 0; width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; background-color: black; color: white; font-family: sans-serif; }
            </style>
          </head>
          <body>
            <div>Invalid stream URL</div>
          </body>
        </html>
      ''');
      return;
    }

    _controller.loadHtmlString('''
      <!DOCTYPE html>
      <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <style>
            body, html { margin: 0; padding: 0; width: 100%; height: 100%; overflow: hidden; background-color: black; }
            img { 
              width: 100vw; 
              height: 100vh; 
              object-fit: fill; 
              display: block;
            }
            .error-message {
              color: white;
              font-family: sans-serif;
              text-align: center;
              padding: 20px;
            }
          </style>
        </head>
        <body>
          <img src="$currentUrl" onerror="document.body.innerHTML='<div class=\'error-message\'>Stream unreachable</div>'" />
        </body>
      </html>
    ''');
  }

  void _sendCommand(String command) {
    _apiService.sendCommand(command);
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 Dark theme color palette for embedded systems
    const Color backgroundDark = Color(0xFF0B0C10);
    const Color surfaceDark = Color(0xFF1F2833);
    const Color accentCyan = Color(0xFF66FCF1);
    const Color accentOrange = Color(0xFFFF9F1C);
    const Color borderSubtle = Color(0xFF45A29E);
    const Color textPrimary = Colors.white;
    const Color textSecondary = Color(0xFFC5C6C7);

    return Scaffold(
      backgroundColor: backgroundDark, // deep, dark background
      body: Stack(
        children: [
          // Sleek dark gradient header
          Container(
            height: 280,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B1E2A), Color(0xFF2D3345)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                Text(
                  'Live Stream',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Camera view and controls',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 20),

                // ---------- Video feed card with neon accents ----------
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accentCyan.withOpacity(0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentCyan.withOpacity(0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18), // slightly inset
                      child: Stack(
                        children: [
                          WebViewWidget(controller: _controller),

                          // Refresh button – futuristic capsule
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: surfaceDark.withOpacity(0.9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: accentCyan.withOpacity(0.6),
                                  width: 1,
                                ),
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.refresh,
                                  color: accentCyan,
                                  size: 18,
                                ),
                                onPressed: _reloadStream,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2833),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.visibility,
                        color: Colors.greenAccent,
                        size: 40,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Detection Status",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _detectedObject,
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),const SizedBox(height: 10),

Row(
  children: [
    const Icon(
      Icons.social_distance,
      color: Colors.orange,
      size: 20,
    ),
    const SizedBox(width: 8),
    Text(
      "${_distance.toStringAsFixed(1)} cm",
      style: const TextStyle(
        color: Colors.orange,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  ],
),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                // ---------- Auto mode card ----------
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: borderSubtle.withOpacity(0.2),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Auto Mode',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isAutoMode
                                  ? 'Autonomous enabled'
                                  : 'Manual control',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isAutoMode,
                        onChanged: (value) {
                          setState(() {
                            _isAutoMode = value;
                          });
                          _apiService.sendAuto(_isAutoMode ? 'B' : 'A');
                        },
                        activeColor: accentOrange,
                        activeTrackColor: accentOrange.withOpacity(0.4),
                        inactiveThumbColor: Colors.grey[400],
                        inactiveTrackColor: Colors.grey[800],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

            if (_isAutoMode) ...[
  GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    childAspectRatio: 1.9,
    children: [

      _DeptButton(
        label: 'Path 1',
        icon: Icons.memory_rounded,
        color: const Color(0xFF00C8FF),
        onTap: () async {
          await _sendDirectCommand('A', 'A');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PathScreen(
                pathName: 'Path 1',
              ),
            ),
          );
        },
      ),

      _DeptButton(
        label: 'Path 2',
        icon: Icons.computer_rounded,
        color: const Color(0xFF7B61FF),
        onTap: () async {
          await _sendDirectCommand('B', 'B');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PathScreen(
                pathName: 'Path 2',
              ),
            ),
          );
        },
      ),

      _DeptButton(
        label: 'Path 3',
        icon: Icons.settings_rounded,
        color: const Color(0xFFFF6B35),
        onTap: () async {
          await _sendDirectCommand('C', 'C');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PathScreen(
                pathName: 'Path 3',
              ),
            ),
          );
        },
      ),

      _DeptButton(
        label: 'Path 4',
        icon: Icons.architecture_rounded,
        color: const Color(0xFF00FF88),
        onTap: () async {
          await _sendDirectCommand('D', 'D');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PathScreen(
                pathName: 'Path 4',
              ),
            ),
          );
        },
      ),

      _DeptButton(
        label: 'Initial Position',
        icon: Icons.home_rounded,
        color: Colors.redAccent,
        onTap: () async {
          await _sendDirectCommand('E', 'Initial Position');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PathScreen(
                pathName: 'Initial Position',
              ),
            ),
          );
        },
      ),
    ],
  ),

  const SizedBox(height: 20),
],
                if (!_isAutoMode) ...[
                  // ---------- Movement control card – glassmorphism ----------
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: surfaceDark,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: borderSubtle.withOpacity(0.2),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(
                                color: accentCyan.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: accentCyan.withOpacity(0.3),
                                  width: 0.5,
                                ),
                              ),
                              child: Icon(
                                Icons.directions_boat,
                                color: accentCyan,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Movement',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Wrap DirectionPad with custom theme to inherit accent colors
                        Theme(
                          data: Theme.of(context).copyWith(
                            primaryColor: accentCyan,
                            colorScheme: Theme.of(context).colorScheme.copyWith(
                              primary: accentCyan,
                              secondary: accentOrange,
                            ),
                          ),
                          child: DirectionPad(
                            onForward: () => _sendCommand('A'),
                            onLeft: () => _sendCommand('C'),
                            onRight: () => _sendCommand('D'),
                            onBackward: () => _sendCommand('B'),
                            onStop: () => _sendCommand('E'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ---------- Conveyer control card ----------
                  // Container(
                  //   padding: const EdgeInsets.all(16),
                  //   decoration: BoxDecoration(
                  //     color: surfaceDark,
                  //     borderRadius: BorderRadius.circular(20),
                  //     border: Border.all(
                  //       color: borderSubtle.withOpacity(0.2),
                  //       width: 0.8,
                  //     ),
                  //     boxShadow: [
                  //       BoxShadow(
                  //         color: Colors.black.withOpacity(0.25),
                  //         blurRadius: 18,
                  //         offset: const Offset(0, 10),
                  //       ),
                  //     ],
                  //   ),
                  //   child: Row(
                  //     children: [
                  //       Expanded(
                  //         child: Column(
                  //           crossAxisAlignment: CrossAxisAlignment.start,
                  //           children: [
                  //             Text(
                  //               'Conveyer',
                  //               style: Theme.of(context).textTheme.titleLarge
                  //                   ?.copyWith(color: textPrimary),
                  //             ),
                  //             const SizedBox(height: 4),
                  //             Text(
                  //               _enabled ? 'System enabled' : 'System disabled',
                  //               style: Theme.of(context).textTheme.labelLarge
                  //                   ?.copyWith(color: textSecondary),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //       Switch(
                  //         value: _enabled,
                  //         onChanged: (value) {
                  //           setState(() {
                  //             _enabled = value;
                  //           });
                  //           _apiService.conveyerCommand(_enabled ? 'A' : 'B');
                  //         },
                  //         activeColor: accentCyan,
                  //         activeTrackColor: accentCyan.withOpacity(0.4),
                  //         inactiveThumbColor: Colors.grey[400],
                  //         inactiveTrackColor: Colors.grey[800],
                  //       ),
                  //     ],
                  //   ),
                  // ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Department shortcut button
class _DeptButton extends StatelessWidget {
  final String label;
  // final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DeptButton({
    required this.label,
    // required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: 1.2,
                    ),
                  ),
                  // Text(
                  //   subtitle,
                  //   maxLines: 1,
                  //   overflow: TextOverflow.ellipsis,
                  //   style: TextStyle(
                  //     fontSize: 10,
                  //     color: Colors.white.withValues(alpha: 0.45),
                  //     letterSpacing: 0.5,
                  //   ),
                  // ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 12,
              color: color.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
