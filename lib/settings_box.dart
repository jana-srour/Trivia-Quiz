import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'mission_provider.dart';
import 'sound_helper.dart';

// Displays a settings dialog box allowing users to toggle sound effects, math mode, and reset unlocked sectors
void showSettingsBox(
  BuildContext context,
  WidgetRef ref, {
  String? ambienceTrack,
  bool loopAmbience = true,
}) {
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setPopupState) {
          final mission = ref.watch(missionProvider);
          final notifier = ref.read(missionProvider.notifier);

          return AlertDialog(
            backgroundColor: const Color(0xFF0B0F17),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Colors.amber, width: 1.5),
            ),
            title: Text(
              'SYSTEM SETTINGS',
              style: GoogleFonts.audiowide(
                fontSize: 18,
                letterSpacing: 1.5,
                color: Colors.amber,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sound Effects',
                      style: GoogleFonts.exo2(
                        fontSize: 16,
                        color: Colors.amber[100],
                      ),
                    ),
                    Switch(
                      value: mission.soundOn,
                      activeThumbColor: Colors.amber,
                      onChanged: (value) {
                        notifier.toggleSound(value);
                        if (!value) {
                          SoundHelper.stopTrack();
                        } else if (ambienceTrack != null) {
                          SoundHelper.playTrack(
                            ambienceTrack,
                            soundOn: true,
                            loop: loopAmbience,
                          );
                        }
                        setPopupState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Math Mode',
                      style: GoogleFonts.exo2(
                        fontSize: 16,
                        color: Colors.amber[100],
                      ),
                    ),
                    Switch(
                      value: mission.mathMode,
                      activeThumbColor: Colors.amber,
                      onChanged: (value) {
                        notifier.toggleMathMode(value);
                        setPopupState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      notifier.resetProgress();
                      setPopupState(() {});
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(
                      'Reset Unlocked Sectors',
                      style: GoogleFonts.chakraPetch(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.amber,
                      side: const BorderSide(color: Colors.amber),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                ),
                child: Text(
                  'DONE',
                  style: GoogleFonts.chakraPetch(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
