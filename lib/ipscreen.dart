import 'package:aquarobo/screens/home.dart';
import 'package:aquarobo/services/api_service.dart';
import 'package:flutter/material.dart';


class IpScreen extends StatefulWidget {
  IpScreen({super.key});
  static const Color backgroundDark = Color(0xFF0B0C10);
  static const Color surfaceDark = Color(0xFF1F2833);
  static const Color accentCyan = Color(0xFF66FCF1);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFC5C6C7);
  static const Color borderSubtle = Color(0xFF45A29E);

  @override
  State<IpScreen> createState() => _IpScreenState();
}

class _IpScreenState extends State<IpScreen> {
  final TextEditingController ipController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: IpScreen.backgroundDark,
      body: Stack(
        children: [
          // Gradient header (same style as other screens)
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Custom title – matches LiveStreamScreen style
                  Text(
                    'Connection Setup',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: IpScreen.textPrimary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter device IP address',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: IpScreen.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Main content card
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: IpScreen.surfaceDark,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: IpScreen.borderSubtle.withOpacity(0.2),
                              width: 0.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                              BoxShadow(
                                color: IpScreen.accentCyan.withOpacity(0.1),
                                blurRadius: 12,
                                spreadRadius: 0,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Icon indicator
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: IpScreen.accentCyan.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: IpScreen.accentCyan.withOpacity(0.3),
                                    width: 0.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.settings_ethernet,
                                  color: IpScreen.accentCyan,
                                  size: 40,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Label
                              Text(
                                'Device IP Address',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: IpScreen.textPrimary),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Enter the IP address of your embedded device',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: IpScreen.textSecondary),
                              ),
                              const SizedBox(height: 24),
                              // IP input field
                              TextField(
                                controller: ipController,
                                style: const TextStyle(
                                  color: IpScreen.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: IpScreen.borderSubtle.withOpacity(
                                        0.3,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: IpScreen.accentCyan,
                                      width: 1.5,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: IpScreen.backgroundDark,
                                  hintText: '192.168.1.100',
                                  hintStyle: const TextStyle(
                                    color: IpScreen.textSecondary,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.router,
                                    color: IpScreen.accentCyan.withOpacity(0.7),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                              // Save button – matches refresh button style
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    if (ipController.text.isNotEmpty) {
                                      ApiService().updateBaseUrl(
                                        "http://${ipController.text}",
                                      );
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const HomeScreen(),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.save),
                                  label: const Text('Connect'),
                                  style:
                                      ElevatedButton.styleFrom(
                                        backgroundColor: IpScreen.accentCyan,
                                        foregroundColor: Colors.black,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        elevation: 0,
                                        shadowColor: IpScreen.accentCyan
                                            .withOpacity(0.4),
                                      ).copyWith(
                                        overlayColor:
                                            MaterialStateProperty.resolveWith<
                                              Color?
                                            >(
                                              (states) =>
                                                  states.contains(
                                                    MaterialState.pressed,
                                                  )
                                                  ? IpScreen.accentCyan
                                                        .withOpacity(0.2)
                                                  : null,
                                            ),
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
