import 'package:material_ui/material_ui.dart';

import 'audio/note_player.dart';
import 'data/piano_fingering_repository.dart';
import 'screens/chord_study_screen.dart';

class ChordCoachApp extends StatelessWidget {
  const ChordCoachApp({
    super.key,
    required this.pianoFingerings,
    required this.player,
  });

  final PianoFingeringRepository pianoFingerings;
  final NotePlayer player;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '코드 운지 학습',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3F51B5),
        useMaterial3: true,
      ),
      home: ChordStudyScreen(pianoFingerings: pianoFingerings, player: player),
    );
  }
}
