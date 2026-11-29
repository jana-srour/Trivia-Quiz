import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../firebase_progress.dart';
import '../mission_provider.dart';
import '../settings_box.dart';
import '../sound_helper.dart';

class TriviaScreen extends ConsumerStatefulWidget {
  const TriviaScreen({super.key});

  @override
  ConsumerState<TriviaScreen> createState() => _TriviaScreenState();
}

class _TriviaScreenState extends ConsumerState<TriviaScreen> {
  List<String> questionTexts = [];
  List<List<String>> allOptions = [];
  List<String> correctAnswers = [];

  bool isLoading = true;
  bool missionFinished = false;
  String? errorMessage;
  int currentIndex = 0;
  int score = 0;
  int? selectedAnswer;
  bool hasAnswered = false;

  // Initialize the trivia screen and load questions
  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  // Clean the text received from the trivia API by decoding URL components and replacing HTML entities
  String cleanText(String text) {
    return Uri.decodeComponent(text)
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&eacute;', 'e');
  }

  // Load trivia questions from the Open Trivia Database API based on the current sector and difficulty
  Future<void> loadQuestions() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final mission = ref.read(missionProvider);
    int categoryId = mission.mathMode ? 19 : 17;

    String difficulty = 'easy';
    if (mission.currentSector == 1) {
      difficulty = 'medium';
    } else if (mission.currentSector >= 2) {
      difficulty = 'hard';
    }

    final url = Uri.parse(
      'https://opentdb.com/api.php?amount=10&category=$categoryId&difficulty=$difficulty&type=multiple&encode=url3986',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode != 200) {
        setState(() {
          errorMessage =
              'Failed to fetch questions (status ${response.statusCode}).';
          isLoading = false;
        });
        return;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List results = (data['results'] as List?) ?? [];

      if (results.isEmpty) {
        setState(() {
          errorMessage = 'No questions available for this sector right now.';
          isLoading = false;
        });
        return;
      }

      List<String> loadedQuestions = [];
      List<List<String>> loadedOptions = [];
      List<String> loadedCorrect = [];

      for (var item in results) {
        final String q = cleanText(item['question'].toString());
        final String correct = cleanText(item['correct_answer'].toString());
        final List wrongList = (item['incorrect_answers'] as List?) ?? [];

        List<String> options = [correct];
        for (var wrong in wrongList) {
          options.add(cleanText(wrong.toString()));
        }
        options.shuffle();

        loadedQuestions.add(q);
        loadedOptions.add(options);
        loadedCorrect.add(correct);
      }

      setState(() {
        questionTexts = loadedQuestions;
        allOptions = loadedOptions;
        correctAnswers = loadedCorrect;
        errorMessage = null;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage =
            'Could not load live trivia. Check your connection and retry.';
        isLoading = false;
      });
    }
  }

  // Check the selected answer, update the score, and play the appropriate sound effect
  void checkAnswer(int index, String chosenOption) {
    if (hasAnswered) return;

    final bool isRight = chosenOption == correctAnswers[currentIndex];
    final bool soundEnabled = ref.read(missionProvider).soundOn;

    setState(() {
      selectedAnswer = index;
      hasAnswered = true;
      if (isRight) {
        score += 100;
      }
    });

    SoundHelper.playEffect(
      isRight ? 'correct_tone.wav' : 'error_tone.wav',
      soundOn: soundEnabled,
    );
  }

  // Move to the next question or finish the mission if all questions have been answered
  void nextStep() {
    if (currentIndex + 1 < questionTexts.length) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
        hasAnswered = false;
      });
    } else {
      final currentSector = ref.read(missionProvider).currentSector;
      ref.read(missionProvider.notifier).finishSector(currentSector, score);
      FirebaseProgressService.submitScore(
        score: score,
        sectorIndex: currentSector,
      );
      setState(() {
        missionFinished = true;
      });
    }
  }

  // Build the trivia screen UI, including question display, answer buttons, and score tracking
  @override
  Widget build(BuildContext context) {
    final mission = ref.watch(missionProvider);
    final String sectorLabel = 'SECTOR 0${mission.currentSector + 1}';
    final bool passedSector = score > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.amber),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/levels');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.amber),
            onPressed: () {
              showSettingsBox(context, ref);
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : errorMessage != null
          ? Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.redAccent, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          color: Colors.redAccent,
                          size: 36,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'TRANSMISSION FAILED',
                          style: GoogleFonts.shareTechMono(
                            fontSize: 13,
                            letterSpacing: 1.5,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.exo2(
                            fontSize: 16,
                            color: Colors.amber[100],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: loadQuestions,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        'RETRY TRANSMISSION',
                        style: GoogleFonts.chakraPetch(
                          fontSize: 17,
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
                ],
              ),
            )
          : missionFinished
          ? Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$sectorLabel // COMPLETE',
                          style: GoogleFonts.shareTechMono(
                            fontSize: 13,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'SCORE: $score / 1000',
                          style: GoogleFonts.audiowide(
                            fontSize: 24,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          passedSector
                              ? 'CLEARANCE GRANTED! Next sector unlocked.'
                              : 'Need more than 800/1000 to unlock next sector.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.exo2(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[100],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/levels');
                      },
                      icon: const Icon(Icons.map),
                      label: Text(
                        'RETURN TO SECTORS',
                        style: GoogleFonts.chakraPetch(
                          fontSize: 17,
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
                ],
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$sectorLabel // Q ${currentIndex + 1}/${questionTexts.length}',
                          style: GoogleFonts.shareTechMono(
                            fontSize: 13,
                            letterSpacing: 1.5,
                            color: Colors.amber,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.amber),
                          ),
                          child: Text(
                            'SCORE: $score',
                            style: GoogleFonts.shareTechMono(
                              fontSize: 13,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    LinearProgressIndicator(
                      value: (currentIndex + 1) / questionTexts.length,
                      minHeight: 6,
                      backgroundColor: Colors.black,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 24),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INCOMING TRANSMISSION',
                            style: GoogleFonts.shareTechMono(
                              fontSize: 11,
                              letterSpacing: 1.5,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            questionTexts[currentIndex],
                            style: GoogleFonts.exo2(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber[100],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    buildAnswerButton(
                      index: 0,
                      letter: 'A',
                      answerText: allOptions[currentIndex][0],
                    ),
                    const SizedBox(height: 12),
                    buildAnswerButton(
                      index: 1,
                      letter: 'B',
                      answerText: allOptions[currentIndex][1],
                    ),
                    const SizedBox(height: 12),
                    buildAnswerButton(
                      index: 2,
                      letter: 'C',
                      answerText: allOptions[currentIndex][2],
                    ),
                    const SizedBox(height: 12),
                    buildAnswerButton(
                      index: 3,
                      letter: 'D',
                      answerText: allOptions[currentIndex][3],
                    ),

                    const SizedBox(height: 20),

                    if (hasAnswered)
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: nextStep,
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(
                            currentIndex + 1 < questionTexts.length
                                ? 'NEXT TRANSMISSION'
                                : 'COMPLETE MISSION',
                            style: GoogleFonts.chakraPetch(
                              fontSize: 17,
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
                  ],
                ),
              ),
            ),
    );
  }

  // Build an answer button with dynamic styling based on selection and correctness
  Widget buildAnswerButton({
    required int index,
    required String letter,
    required String answerText,
  }) {
    final bool isSelected = selectedAnswer == index;
    final bool isCorrectOption = answerText == correctAnswers[currentIndex];

    Color bgColor = Colors.black;
    Color fgColor = Colors.amber;

    if (hasAnswered) {
      if (isCorrectOption) {
        bgColor = Colors.green;
        fgColor = Colors.white;
      } else if (isSelected) {
        bgColor = Colors.red;
        fgColor = Colors.white;
      }
    } else if (isSelected) {
      bgColor = Colors.amber;
      fgColor = Colors.black;
    }

    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: () => checkAnswer(index, answerText),
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          side: const BorderSide(color: Colors.amber, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          children: [
            Text(
              '[$letter]',
              style: GoogleFonts.shareTechMono(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                answerText,
                style: GoogleFonts.chakraPetch(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
