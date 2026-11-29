import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../firebase_progress.dart';
import '../mission_provider.dart';
import '../settings_box.dart';
import '../sound_helper.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isSigningIn = false;

  // Play background music when the HomeScreen is initialized
  @override
  void initState() {
    super.initState();
    final bool soundOn = ref.read(missionProvider).soundOn;
    SoundHelper.playTrack('sci-fi-bass.wav', soundOn: soundOn, loop: true);
  }

  // Handle Google Sign-In and load progress from Firebase
  Future<void> _handleGoogleSignIn() async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);

    try {
      final credential = await FirebaseProgressService.signInWithGoogle();
      if (credential?.user != null) {
        await ref.read(missionProvider.notifier).loadFromCloud();
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Signed in as ${credential!.user!.email ?? 'Pilot'} — progress synced.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sign-in failed. Check Firebase Google Auth.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  // Handle Sign-Out and clear local state
  Future<void> _handleSignOut() async {
    await FirebaseProgressService.signOut();
    if (mounted) {
      setState(() {});
    }
  }

  // Build the Home Screen UI
  @override
  Widget build(BuildContext context) {
    final user = FirebaseProgressService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.amber),
            onPressed: () {
              showSettingsBox(context, ref, ambienceTrack: 'sci-fi-bass.wav');
            },
          ),
        ],
        title: Text(
          'TRIVIA QUIZ',
          style: GoogleFonts.audiowide(
            fontSize: 24,
            letterSpacing: 2.5,
            color: Colors.amber,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'FLIGHT DECK // READY',
                style: GoogleFonts.shareTechMono(
                  fontSize: 13,
                  letterSpacing: 2.0,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome to the Trivia Quiz!',
                textAlign: TextAlign.center,
                style: GoogleFonts.exo2(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[100],
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: 280,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/levels');
                  },
                  icon: const Icon(Icons.rocket_launch),
                  label: Text(
                    user == null ? 'Play as Guest' : 'Launch Sectors',
                    style: GoogleFonts.chakraPetch(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: 280,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _isSigningIn
                      ? null
                      : (user == null ? _handleGoogleSignIn : _handleSignOut),
                  icon: Icon(
                    user == null ? Icons.cloud_upload_outlined : Icons.logout,
                  ),
                  label: Text(
                    _isSigningIn
                        ? 'Signing In...'
                        : (user == null
                              ? 'Sign In to Save Progress'
                              : 'Sign Out (${user.email ?? 'Signed In'})'),
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.chakraPetch(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amber,
                    backgroundColor: Colors.black,
                    side: const BorderSide(color: Colors.amber, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Text(
                user == null
                    ? 'Guest mode does not sync high scores'
                    : 'Cloud sync active for ${user.uid}',
                style: GoogleFonts.rajdhani(
                  fontSize: 15,
                  color: Colors.amber[100],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
