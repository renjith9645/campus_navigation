import 'package:flutter/material.dart';
import 'live_stream_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 🎨 Dark theme palette (consistent with LiveStreamScreen)
  static const Color backgroundDark = Color(0xFF0B0C10);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundDark, // seamless dark background
      body: const LiveStreamScreen(),
    );
  }
}
