import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../firebase_progress.dart';
import '../mission_provider.dart';
import '../settings_box.dart';
import '../sound_helper.dart';

class LevelsScreen extends ConsumerStatefulWidget {
  const LevelsScreen({super.key});

  @override
  ConsumerState<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends ConsumerState<LevelsScreen> {
  int selectedSector = 0;

  // Helper function to determine the highest unlocked sector
  int _highestUnlockedSector(MissionState mission) {
    if (mission.sector3Unlocked) return 3;
    if (mission.sector2Unlocked) return 2;
    if (mission.sector1Unlocked) return 1;
    return 0;
  }

  // Initialize the selected sector based on the highest unlocked sector and set up sound and state listeners
  @override
  void initState() {
    super.initState();
    final mission = ref.read(missionProvider);
    selectedSector = _highestUnlockedSector(mission);

    SoundHelper.playTrack(
      'sci-fi-bass.wav',
      soundOn: mission.soundOn,
      loop: true,
    );

    ref.listenManual<MissionState>(missionProvider, (previous, next) {
      final highest = _highestUnlockedSector(next);
      if (highest != _highestUnlockedSector(previous ?? const MissionState())) {
        setState(() {
          selectedSector = highest;
        });
      }
    });
  }

  // Build the Levels Screen UI, including sector cards and a live leaderboard
  @override
  Widget build(BuildContext context) {
    final mission = ref.watch(missionProvider);

    String selectedCode = 'SECTOR 01';
    if (selectedSector == 1) {
      selectedCode = 'SECTOR 02';
    } else if (selectedSector == 2) {
      selectedCode = 'SECTOR 03';
    } else if (selectedSector == 3) {
      selectedCode = 'SECTOR 04';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.amber),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.amber),
            onPressed: () {
              showSettingsBox(context, ref, ambienceTrack: 'sci-fi-bass.wav');
            },
          ),
        ],
        title: Text(
          'MISSION SECTORS',
          style: GoogleFonts.audiowide(
            fontSize: 22,
            letterSpacing: 2.2,
            color: Colors.amber,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SCORE > 800/1000 TO UNLOCK NEXT SECTOR',
              style: GoogleFonts.shareTechMono(
                fontSize: 12,
                letterSpacing: 1.5,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    buildSectorCard(
                      index: 0,
                      code: 'SECTOR 01 // 10 Qs',
                      title: 'CADET ORBIT',
                      subtitle: 'Basic astrophysics, planets & solar system',
                      icon: Icons.public,
                      unlocked: true,
                    ),
                    const SizedBox(height: 14),
                    buildSectorCard(
                      index: 1,
                      code: 'SECTOR 02 // 10 Qs',
                      title: 'DEEP SPACE',
                      subtitle: 'Nebulae, black holes & stellar evolution',
                      icon: Icons.auto_awesome,
                      unlocked: mission.sector1Unlocked,
                    ),
                    const SizedBox(height: 14),
                    buildSectorCard(
                      index: 2,
                      code: 'SECTOR 03 // 10 Qs',
                      title: 'QUANTUM CORE',
                      subtitle: 'Relativity, dark matter & mission history',
                      icon: Icons.memory,
                      unlocked: mission.sector2Unlocked,
                    ),
                    const SizedBox(height: 14),
                    buildSectorCard(
                      index: 3,
                      code: 'SECTOR 04 // 10 Qs',
                      title: 'EVENT HORIZON',
                      subtitle: 'Deep-space physics & final mission',
                      icon: Icons.rocket,
                      unlocked: mission.sector3Unlocked,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(missionProvider.notifier)
                      .selectSector(selectedSector);
                  SoundHelper.stopTrack();
                  Navigator.pushReplacementNamed(context, '/trivia');
                },
                icon: const Icon(Icons.rocket_launch),
                label: Text(
                  'LAUNCH $selectedCode',
                  style: GoogleFonts.chakraPetch(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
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

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.6)),
              ),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseProgressService.leaderboardStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(6.0),
                        child: CircularProgressIndicator(color: Colors.amber),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'LIVE FEED UNAVAILABLE',
                      style: GoogleFonts.shareTechMono(
                        fontSize: 12,
                        color: Colors.redAccent,
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Text(
                      'No live scores posted yet. Finish a mission to claim #1!',
                      style: GoogleFonts.rajdhani(
                        fontSize: 14,
                        color: Colors.amber[100],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'LIVE LEADERBOARD // TOP PILOTS',
                        style: GoogleFonts.shareTechMono(
                          fontSize: 12,
                          letterSpacing: 1.5,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...docs.take(3).toList().asMap().entries.map((entry) {
                        final rank = entry.key + 1;
                        final Object? rawData = entry.value.data();
                        final Map<String, dynamic> data = rawData is Map
                            ? Map<String, dynamic>.from(rawData)
                            : <String, dynamic>{};
                        final String name = (data['pilotName'] ?? 'Pilot')
                            .toString();
                        final int best = (data['bestScore'] as int?) ?? 0;
                        final String sector = (data['sector'] ?? 'SECTOR 01')
                            .toString();

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '#$rank  $name · $sector',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.exo2(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[100],
                                  ),
                                ),
                              ),
                              Text(
                                '$best PTS',
                                style: GoogleFonts.shareTechMono(
                                  fontSize: 12,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build a card widget for each sector, indicating whether it's unlocked and allowing selection
  Widget buildSectorCard({
    required int index,
    required String code,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool unlocked,
  }) {
    final bool isSelected = selectedSector == index && unlocked;

    Color borderColor = Colors.amber;
    IconData rightIcon = isSelected
        ? Icons.radio_button_checked
        : Icons.radio_button_unchecked;

    if (!unlocked) {
      borderColor = Colors.grey;
      rightIcon = Icons.lock;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if (unlocked) {
          setState(() {
            selectedSector = index;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isSelected ? 2.0 : 1.0),
        ),
        child: Row(
          children: [
            Icon(icon, color: unlocked ? Colors.amber : Colors.grey, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 11,
                      color: unlocked ? Colors.amber : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: GoogleFonts.exo2(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: unlocked ? Colors.amber[100] : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.rajdhani(
                      fontSize: 14,
                      color: unlocked ? Colors.amber[100] : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              rightIcon,
              color: unlocked ? Colors.amber : Colors.grey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
