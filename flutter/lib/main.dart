import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'audio/note_player.dart';
import 'data/piano_fingering_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final fingerings = await PianoFingeringRepository.load();
  final player = MidiProNotePlayer();
  await player.init();
  runApp(ChordCoachApp(pianoFingerings: fingerings, player: player));
}
