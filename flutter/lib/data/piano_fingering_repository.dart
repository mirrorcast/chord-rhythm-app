import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/chord.dart';
import '../models/piano_fingering.dart';

/// assets/data/piano_fingerings.json 을 읽어 코드별 운지를 돌려준다.
///
/// 조회 순서: overrides(코드·전위·손 일치) → defaults(음 개수·전위 일치).
/// 운지는 규칙으로 계산하지 않고 데이터로 관리해서, 선생님이 JSON만
/// 고치면 앱에 반영되도록 한다.
class PianoFingeringRepository {
  PianoFingeringRepository._(this._defaults, this._overrides);

  final Map<String, List<int>> _defaults;
  final Map<String, List<int>> _overrides;

  static const assetPath = 'assets/data/piano_fingerings.json';

  static Future<PianoFingeringRepository> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return PianoFingeringRepository.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  factory PianoFingeringRepository.fromJson(Map<String, dynamic> json) {
    final defaults = <String, List<int>>{};
    for (final e in json['defaults'] as List) {
      final m = e as Map<String, dynamic>;
      for (final hand in Hand.values) {
        defaults[_defaultKey(
          m['noteCount'] as int,
          m['inversion'] as int,
          hand,
        )] = List<int>.from(
          m[hand.name] as List,
        );
      }
    }
    final overrides = <String, List<int>>{};
    for (final e in (json['overrides'] as List? ?? const [])) {
      final m = e as Map<String, dynamic>;
      final hand = Hand.values.byName(m['hand'] as String);
      overrides[_overrideKey(
        m['chord'] as String,
        m['inversion'] as int,
        hand,
      )] = List<int>.from(
        m['fingers'] as List,
      );
    }
    return PianoFingeringRepository._(defaults, overrides);
  }

  static String _defaultKey(int count, int inversion, Hand hand) =>
      '$count/$inversion/${hand.name}';

  static String _overrideKey(String chordKey, int inversion, Hand hand) =>
      '$chordKey/$inversion/${hand.name}';

  /// [hand] 로 [chord] 를 칠 때의 음과 손가락 번호.
  /// 오른손은 C4 옥타브, 왼손은 C3 옥타브에 놓는다.
  PianoFingering fingeringFor(Chord chord, Hand hand) {
    final notes = chord.midiNotes(
      baseOctaveMidi: hand == Hand.right ? 60 : 48,
      maxMidi: hand == Hand.right ? 83 : 71,
    );
    final fingers =
        _overrides[_overrideKey(chord.key, chord.inversion, hand)] ??
        _defaults[_defaultKey(notes.length, chord.inversion, hand)];
    if (fingers == null || fingers.length != notes.length) {
      throw StateError('운지 데이터 없음: $chord ${hand.name}');
    }
    return PianoFingering(hand: hand, notes: notes, fingers: fingers);
  }
}
