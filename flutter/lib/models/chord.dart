import 'note.dart';

/// 코드 종류. [intervals]는 근음 기준 반음 간격.
enum ChordQuality {
  major('', '메이저', [0, 4, 7]),
  minor('m', '마이너', [0, 3, 7]),
  diminished('dim', '디미니시', [0, 3, 6]),
  augmented('aug', '어그먼트', [0, 4, 8]),
  sus2('sus2', 'sus2', [0, 2, 7]),
  sus4('sus4', 'sus4', [0, 5, 7]),
  dominant7('7', '도미넌트 7', [0, 4, 7, 10]),
  major7('maj7', '메이저 7', [0, 4, 7, 11]),
  minor7('m7', '마이너 7', [0, 3, 7, 10]),
  halfDiminished7('m7♭5', '하프 디미니시', [0, 3, 6, 10]),
  diminished7('dim7', '디미니시 7', [0, 3, 6, 9]);

  const ChordQuality(this.symbol, this.koreanName, this.intervals);

  /// 코드 기호 뒤에 붙는 접미사 (예: "m7").
  final String symbol;
  final String koreanName;
  final List<int> intervals;

  int get noteCount => intervals.length;

  /// 기본형 포함 가능한 전위 개수 (3화음 = 3, 7화음 = 4).
  int get inversionCount => intervals.length;
}

enum Hand {
  right('오른손'),
  left('왼손');

  const Hand(this.koreanName);
  final String koreanName;
}

/// 근음 + 종류 + 전위로 정해지는 하나의 코드 보이싱.
class Chord {
  const Chord({
    required this.rootPitchClass,
    required this.quality,
    this.inversion = 0,
  }) : assert(rootPitchClass >= 0 && rootPitchClass < 12),
       assert(inversion >= 0);

  /// 0 = C, 1 = D♭ ... 11 = B
  final int rootPitchClass;
  final ChordQuality quality;

  /// 0 = 기본형, 1 = 1전위, 2 = 2전위, 3 = 3전위(7화음만)
  final int inversion;

  String get rootName => Note.pitchClassNames[rootPitchClass];

  /// 예: "Cm7", "E♭maj7". 전위면 "C/E"처럼 베이스음을 붙임.
  String get symbol {
    final base = '$rootName${quality.symbol}';
    if (inversion == 0) return base;
    final bassPc = (rootPitchClass + quality.intervals[inversion]) % 12;
    return '$base/${Note.pitchClassNames[bassPc]}';
  }

  /// "C:maj7" 형태의 키. 운지 JSON의 overrides에서 사용.
  String get key =>
      '${Note.sharpNames[rootPitchClass].replaceAll('♯', '#')}:'
      '${quality.name}';

  String get inversionLabel => inversion == 0 ? '기본형' : '$inversion전위';

  /// 실제로 누를 MIDI 음들 (낮은 음 → 높은 음).
  ///
  /// [baseOctaveMidi]는 근음이 들어갈 옥타브의 C (예: 60 = C4).
  /// 결과의 가장 높은 음이 [maxMidi]를 넘으면 한 옥타브 내림.
  List<int> midiNotes({int baseOctaveMidi = 60, int? maxMidi}) {
    assert(inversion < quality.inversionCount);
    final root = baseOctaveMidi + rootPitchClass;
    final notes = quality.intervals.map((i) => root + i).toList();
    for (var i = 0; i < inversion; i++) {
      notes.add(notes.removeAt(0) + 12);
    }
    if (maxMidi != null && notes.last > maxMidi) {
      return notes.map((n) => n - 12).toList();
    }
    return notes;
  }

  /// 코드 구성음 이름 (근음 순서, 예: C E G).
  List<String> get toneNames =>
      quality.intervals.map((i) => Note.name(rootPitchClass + i)).toList();

  Chord copyWith({int? rootPitchClass, ChordQuality? quality, int? inversion}) {
    final q = quality ?? this.quality;
    var inv = inversion ?? this.inversion;
    if (inv >= q.inversionCount) inv = 0;
    return Chord(
      rootPitchClass: rootPitchClass ?? this.rootPitchClass,
      quality: q,
      inversion: inv,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Chord &&
      other.rootPitchClass == rootPitchClass &&
      other.quality == quality &&
      other.inversion == inversion;

  @override
  int get hashCode => Object.hash(rootPitchClass, quality, inversion);

  @override
  String toString() => 'Chord($symbol, $inversionLabel)';
}
