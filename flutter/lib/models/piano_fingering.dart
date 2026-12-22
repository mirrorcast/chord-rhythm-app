import 'chord.dart';

/// 피아노 한 손의 운지. [fingers]는 [notes]와 같은 순서(낮은 음 → 높은 음).
class PianoFingering {
  const PianoFingering({
    required this.hand,
    required this.notes,
    required this.fingers,
  }) : assert(notes.length == fingers.length);

  final Hand hand;
  final List<int> notes;
  final List<int> fingers;

  /// MIDI 번호 → 손가락 번호
  Map<int, int> get fingerByNote => {
    for (var i = 0; i < notes.length; i++) notes[i]: fingers[i],
  };
}
