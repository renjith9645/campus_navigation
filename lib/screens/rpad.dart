import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:aquarobo/services/api_service.dart';

class PathScreen extends StatefulWidget {
  final String pathName;

  const PathScreen({
    super.key,
    required this.pathName,
  });

  @override
  State<PathScreen> createState() => _PathScreenState();
}

class _PathScreenState extends State<PathScreen> {
  late final WebViewController _mapController;

  double _zoomLevel = 1.0;

  @override
  void initState() {
    super.initState();

    _mapController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (error) {
            debugPrint(
              "Map Error : ${error.description}",
            );
          },
        ),
      )
      ..loadRequest(
        Uri.parse("$baseUrl/map_feed"),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101B3A),
      appBar: AppBar(
        title: Text(widget.pathName),
        backgroundColor: const Color(0xFF101B3A),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF1F2833),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "Road Map",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5.0,
                      child: Transform.scale(
                        scale: _zoomLevel,
                        child: WebViewWidget(
                          controller: _mapController,
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    right: 10,
                    top: 10,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: "zoomIn",
                          backgroundColor: Colors.green,
                          onPressed: () {
                            setState(() {
                              _zoomLevel += 0.2;
                            });
                          },
                          child: const Icon(Icons.add),
                        ),

                        const SizedBox(height: 10),

                        FloatingActionButton.small(
                          heroTag: "zoomOut",
                          backgroundColor: Colors.red,
                          onPressed: () {
                            setState(() {
                              if (_zoomLevel > 0.6) {
                                _zoomLevel -= 0.2;
                              }
                            });
                          },
                          child: const Icon(Icons.remove),
                        ),

                        const SizedBox(height: 10),

                        FloatingActionButton.small(
                          heroTag: "resetZoom",
                          backgroundColor: Colors.blue,
                          onPressed: () {
                            setState(() {
                              _zoomLevel = 1.0;
                            });
                          },
                          child: const Icon(
                            Icons.center_focus_strong,
                          ),
                        ),

                        const SizedBox(height: 10),

                        FloatingActionButton.small(
                          heroTag: "refreshMap",
                          backgroundColor: Colors.orange,
                          onPressed: () {
                            _mapController.reload();
                          },
                          child: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}