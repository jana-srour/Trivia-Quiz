import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../mission_provider.dart';
import '../sound_helper.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _navTimer;

  // Initialize the splash screen, play intro music, and navigate to the home screen after a delay
  @override
  void initState() {
    super.initState();

    final bool soundOn = ref.read(missionProvider).soundOn;
    SoundHelper.playTrack('space_intro.mp3', soundOn: soundOn);

    _navTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    });
  }

  // Cancel the navigation timer when the splash screen is disposed
  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  // Build the splash screen UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      body: Center(
        child: Text(
          'TRIVIA QUIZ',
          style: GoogleFonts.audiowide(
            fontSize: 28,
            letterSpacing: 3.0,
            color: Colors.amber,
          ),
        ),
      ),
    );
  }
}
