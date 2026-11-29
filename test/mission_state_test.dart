import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trivia/mission_provider.dart';

void main() {
  group('MissionState & MissionNotifier', () {
    test('unlocks next sector only when score is greater than 500', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(missionProvider.notifier)
        ..enableCloudSync = false;

      notifier.finishSector(0, 500);
      expect(container.read(missionProvider).sector1Unlocked, isFalse);

      notifier.finishSector(0, 600);
      expect(container.read(missionProvider).sector1Unlocked, isTrue);
    });

    test('toggles sound and math mode cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(missionProvider.notifier)
        ..enableCloudSync = false;

      notifier.toggleSound(false);
      notifier.toggleMathMode(true);

      expect(container.read(missionProvider).soundOn, isFalse);
      expect(container.read(missionProvider).mathMode, isTrue);
    });

    test('resets progress back to locked defaults', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(missionProvider.notifier)
        ..enableCloudSync = false;

      notifier.selectSector(2);
      notifier.finishSector(0, 700);
      notifier.finishSector(1, 700);
      notifier.resetProgress();

      final state = container.read(missionProvider);
      expect(state.currentSector, 0);
      expect(state.sector1Unlocked, isFalse);
      expect(state.sector2Unlocked, isFalse);
      expect(state.sector3Unlocked, isFalse);
    });

    test('serializes and restores MissionState via toMap and fromMap', () {
      const original = MissionState(
        currentSector: 2,
        sector1Unlocked: true,
        sector2Unlocked: true,
        sector3Unlocked: false,
        soundOn: false,
        mathMode: true,
      );

      final restored = MissionState.fromMap(original.toMap());
      expect(restored.currentSector, restored.currentSector);
      expect(restored.currentSector, 2);
      expect(restored.sector1Unlocked, isTrue);
      expect(restored.sector2Unlocked, isTrue);
      expect(restored.sector3Unlocked, isFalse);
      expect(restored.soundOn, isFalse);
      expect(restored.mathMode, isTrue);
    });
  });
}
