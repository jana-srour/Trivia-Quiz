import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_progress.dart';

class MissionState {
  final bool sector1Unlocked;
  final bool sector2Unlocked;
  final bool sector3Unlocked;
  final int currentSector;
  final bool soundOn;
  final bool mathMode;

  const MissionState({
    this.sector1Unlocked = false,
    this.sector2Unlocked = false,
    this.sector3Unlocked = false,
    this.currentSector = 0,
    this.soundOn = true,
    this.mathMode = false,
  });

  MissionState copyWith({
    bool? sector1Unlocked,
    bool? sector2Unlocked,
    bool? sector3Unlocked,
    int? currentSector,
    bool? soundOn,
    bool? mathMode,
  }) {
    return MissionState(
      sector1Unlocked: sector1Unlocked ?? this.sector1Unlocked,
      sector2Unlocked: sector2Unlocked ?? this.sector2Unlocked,
      sector3Unlocked: sector3Unlocked ?? this.sector3Unlocked,
      currentSector: currentSector ?? this.currentSector,
      soundOn: soundOn ?? this.soundOn,
      mathMode: mathMode ?? this.mathMode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sector1Unlocked': sector1Unlocked,
      'sector2Unlocked': sector2Unlocked,
      'sector3Unlocked': sector3Unlocked,
      'currentSector': currentSector,
      'soundOn': soundOn,
      'mathMode': mathMode,
    };
  }

  factory MissionState.fromMap(Map<String, dynamic> map) {
    return MissionState(
      sector1Unlocked: map['sector1Unlocked'] as bool? ?? false,
      sector2Unlocked: map['sector2Unlocked'] as bool? ?? false,
      sector3Unlocked: map['sector3Unlocked'] as bool? ?? false,
      currentSector: map['currentSector'] as int? ?? 0,
      soundOn: map['soundOn'] as bool? ?? true,
      mathMode: map['mathMode'] as bool? ?? false,
    );
  }
}

class MissionNotifier extends Notifier<MissionState> {
  // Set to false in unit tests when Firebase is not initialized
  bool enableCloudSync = true;

  // The initial state of the mission progress
  @override
  MissionState build() {
    return const MissionState();
  }

  // Synchronizes the current state to the cloud if cloud sync is enabled
  void _syncCloud() {
    if (!enableCloudSync) return;
    FirebaseProgressService.saveProgress(state.toMap());
  }

  // Loads the mission progress from the cloud if cloud sync is enabled
  Future<void> loadFromCloud() async {
    if (!enableCloudSync) return;
    final data = await FirebaseProgressService.loadProgress();
    if (data != null) {
      state = MissionState.fromMap(data);
    } else {
      _syncCloud();
    }
  }

  // Selects the current sector by index (0, 1, or 2)
  void selectSector(int index) {
    state = state.copyWith(currentSector: index);
  }

  // Unlocks the next sector if the score is greater than 500
  void finishSector(int sectorIndex, int score) {
    if (score <= 500) return;

    if (sectorIndex == 0) {
      state = state.copyWith(sector1Unlocked: true);
    } else if (sectorIndex == 1) {
      state = state.copyWith(sector2Unlocked: true);
    } else if (sectorIndex == 2) {
      state = state.copyWith(sector3Unlocked: true);
    }
    _syncCloud();
  }

  // Toggles the sound setting
  void toggleSound(bool value) {
    state = state.copyWith(soundOn: value);
    _syncCloud();
  }

  // Toggles the math mode setting
  void toggleMathMode(bool value) {
    state = state.copyWith(mathMode: value);
    _syncCloud();
  }

  // Resets the mission progress back to the default locked state
  void resetProgress() {
    state = state.copyWith(
      sector1Unlocked: false,
      sector2Unlocked: false,
      sector3Unlocked: false,
      currentSector: 0,
    );
    _syncCloud();
  }
}

// The provider for the MissionNotifier, allowing access to the mission state and actions
final missionProvider = NotifierProvider<MissionNotifier, MissionState>(
  MissionNotifier.new,
);
