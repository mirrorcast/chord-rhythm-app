import 'chord.dart';

/// 4현 베이스 표준 튜닝(낮은 줄부터 E1 A1 D2 G2)의 개방현 MIDI 번호.
const List<int> standardBassTuning = [28, 33, 38, 43];
const List<String> standardBassStringNames = ['E', 'A', 'D', 'G'];

/// 지판 위 한 음의 위치.
class BassPosition {
  const BassPosition({
    required this.string,
    required this.fret,
    required this.finger,
    required this.midi,
    required this.chordToneIndex,
  });

  /// 0 = E(가장 낮은 줄) ... 3 = G
  final int string;

  /// 0 = 개방현
  final int fret;

  /// 0 = 개방현, 1 = 검지, 2 = 중지, 3 = 약지, 4 = 새끼
  final int finger;
  final int midi;

  /// 코드 구성음 중 몇 번째인지 (0 = 근음, 1 = 3음, 2 = 5음, 3 = 7음)
  final int chordToneIndex;

  @override
  String toString() => 'S$string F$fret f$finger';
}

/// 베이스 코드 아르페지오 운지.
///
/// [handPosition] 은 검지가 놓이는 프렛. 한 손가락이 한 프렛을 맡는
/// "1 finger per fret" 방식으로 [handPosition]..[handPosition]+3 프렛을 쓴다.
/// 디미니시 7처럼 넓은 코드는 새끼손가락이 +4 프렛까지 뻗을 수 있다.
class BassFingering {
  const BassFingering({required this.handPosition, required this.positions});

  final int handPosition;

  /// 연주 순서(낮은 음 → 높은 음). 마지막은 옥타브 위 근음.
  final List<BassPosition> positions;
}

/// 베이스 운지 계산기.
///
/// 피아노와 달리 베이스는 코드를 한 음씩(아르페지오) 치므로, 규칙으로
/// 위치를 찾는다: 근음을 E줄 또는 A줄에 두고, 4프렛 범위 안에서 다음
/// 구성음을 같은 줄이나 위 줄에서 찾는다. 범위 안에서 다 찾지 못하면
/// 그 손 위치는 버린다.
class BassFingeringCalculator {
  const BassFingeringCalculator({
    this.tuning = standardBassTuning,
    this.maxFret = 15,
  });

  final List<int> tuning;
  final int maxFret;

  /// [chord] 의 아르페지오 운지. 전위면 그 베이스음부터 시작한다.
  /// [includeOctave] 가 true 면 시작음의 옥타브 위 음을 마지막에 더한다.
  BassFingering fingeringFor(Chord chord, {bool includeOctave = true}) {
    final intervals = chord.quality.intervals;
    final order = [
      for (var i = 0; i < intervals.length; i++)
        (chord.inversion + i) % intervals.length,
    ];

    BassFingering? best;
    var bestScore = 1 << 30;
    // 먼저 4프렛 안에서 찾고, 없으면 새끼손가락을 한 칸 더 뻗는(스트레치) 운지를 찾는다.
    for (final stretch in [false, true]) {
      for (var startString = 0; startString < 2; startString++) {
        for (var pos = 1; pos + 3 <= maxFret; pos++) {
          final result = _tryPosition(
            chord,
            order,
            startString,
            pos,
            includeOctave: includeOctave,
            stretch: stretch,
          );
          if (result == null) continue;
          // 낮은 포지션, E줄 시작을 선호. 개방현은 옮겨 쓸 수 없는 모양이라 크게 감점.
          // 시작음은 검지·중지로 짚는 기본 패턴을 선호한다.
          final open = result.positions.where((p) => p.fret == 0).length;
          final weakStart = result.positions.first.finger > 2 ? 1 : 0;
          final score = pos * 10 + startString * 5 + open * 25 + weakStart * 40;
          if (score < bestScore) {
            bestScore = score;
            best = result;
          }
        }
      }
      if (best != null) break;
    }
    if (best == null) {
      throw StateError('베이스 운지를 찾지 못함: $chord');
    }
    return best;
  }

  BassFingering? _tryPosition(
    Chord chord,
    List<int> toneOrder,
    int startString,
    int pos, {
    required bool includeOctave,
    required bool stretch,
  }) {
    final top = pos + (stretch ? 4 : 3);
    final intervals = chord.quality.intervals;
    final bassInterval = intervals[toneOrder.first];
    final bassPc = (chord.rootPitchClass + bassInterval) % 12;

    // 시작 줄에서 손 범위 안의 베이스음 프렛 찾기
    int? startFret;
    for (var f = pos; f <= pos + 3; f++) {
      if ((tuning[startString] + f) % 12 == bassPc) startFret = f;
    }
    if (startFret == null) return null;
    final startMidi = tuning[startString] + startFret;

    // 목표 음높이: 시작음부터 위로 쌓기
    final targets = <(int midi, int toneIndex)>[];
    for (final idx in toneOrder) {
      final rel = (intervals[idx] - bassInterval + 12) % 12;
      targets.add((startMidi + rel, idx));
    }
    if (includeOctave) targets.add((startMidi + 12, toneOrder.first));

    final positions = <BassPosition>[];
    var minString = startString;
    for (final (midi, toneIndex) in targets) {
      BassPosition? found;
      for (var s = minString; s < tuning.length && found == null; s++) {
        final fret = midi - tuning[s];
        final inHand = fret >= pos && fret <= top;
        final open = fret == 0;
        if (inHand || open) {
          found = BassPosition(
            string: s,
            fret: fret,
            finger: open ? 0 : (fret - pos + 1).clamp(1, 4),
            midi: midi,
            chordToneIndex: toneIndex,
          );
        }
      }
      if (found == null) return null;
      positions.add(found);
      minString = found.string;
    }
    return BassFingering(handPosition: pos, positions: positions);
  }
}
