import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trivia/mission_provider.dart';

void main() {
  testWidgets('MissionState reflects toggled mathMode inside ProviderScope', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              final mission = ref.watch(missionProvider);
              return Scaffold(
                body: Column(
                  children: [
                    Text(mission.mathMode ? 'MATH MODE ON' : 'SCIENCE MODE'),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(missionProvider.notifier)
                          ..enableCloudSync = false
                          ..toggleMathMode(!mission.mathMode);
                      },
                      child: const Text('TOGGLE MODE'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('SCIENCE MODE'), findsOneWidget);
    await tester.tap(find.text('TOGGLE MODE'));
    await tester.pump();
    expect(find.text('MATH MODE ON'), findsOneWidget);
  });
}
