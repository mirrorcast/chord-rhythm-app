/// 음이름과 MIDI 번호 관련 유틸리티.
///
/// MIDI 번호 60 = C4(가운데 도).
class Note {
  Note._();

  /// 근음 표기에 쓰는 기본 이름 (흑건은 실용적인 표기를 하나씩 고름).
  static const List<String> pitchClassNames = [
    'C',
    'D♭',
    'D',
    'E♭',
    'E',
    'F',
    'F♯',
    'G',
    'A♭',
    'A',
    'B♭',
    'B',
  ];

  static const List<String> sharpNames = [
    'C',
    'C♯',
    'D',
    'D♯',
    'E',
    'F',
    'F♯',
    'G',
    'G♯',
    'A',
    'A♯',
    'B',
  ];

  static const List<String> flatNames = [
    'C',
    'D♭',
    'D',
    'E♭',
    'E',
    'F',
    'G♭',
    'G',
    'A♭',
    'A',
    'B♭',
    'B',
  ];

  static int pitchClass(int midi) => midi % 12;

  static int octave(int midi) => midi ~/ 12 - 1;

  static bool isBlackKey(int midi) =>
      const {1, 3, 6, 8, 10}.contains(midi % 12);

  /// 예: 60 -> "C4"
  static String nameWithOctave(int midi, {bool preferFlats = true}) {
    final names = preferFlats ? flatNames : sharpNames;
    return '${names[pitchClass(midi)]}${octave(midi)}';
  }

  static String name(int midi, {bool preferFlats = true}) =>
      (preferFlats ? flatNames : sharpNames)[pitchClass(midi)];
}
