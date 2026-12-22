import 'package:chord_coach/models/bass_fingering.dart';
import 'package:chord_coach/models/chord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calc = BassFingeringCalculator();

  test('모든 코드·전위에 베이스 운지가 있고, 음높이와 손가락이 맞다', () {
    for (var pc = 0; pc < 12; pc++) {
      for (final q in ChordQuality.values) {
        for (var inv = 0; inv < q.inversionCount; inv++) {
          final chord = Chord(rootPitchClass: pc, quality: q, inversion: inv);
          final f = calc.fingeringFor(chord);
          expect(f.positions.length, q.noteCount + 1, reason: '$chord');
          for (var i = 0; i < f.positions.length; i++) {
            final p = f.positions[i];
            expect(standardBassTuning[p.string] + p.fret, p.midi);
            if (p.fret == 0) {
              expect(p.finger, 0);
            } else {
              expect(p.finger, (p.fret - f.handPosition + 1).clamp(1, 4));
              expect(p.fret - f.handPosition, inInclusiveRange(0, 4));
              expect(p.finger, inInclusiveRange(1, 4));
            }
            if (i > 0) {
              expect(p.midi, greaterThan(f.positions[i - 1].midi));
            }
          }
          // 구성음 음이름이 코드와 일치
          final pcs = {for (final p in f.positions) p.midi % 12};
          final expected = {for (final iv in q.intervals) (pc + iv) % 12};
          expect(pcs, expected, reason: '$chord');
        }
      }
    }
  });

  test('G 메이저: E줄 3프렛 중지에서 시작 (2포지션)', () {
    const g = Chord(rootPitchClass: 7, quality: ChordQuality.major);
    final f = calc.fingeringFor(g);
    final first = f.positions.first;
    expect((first.string, first.fret, first.finger), (0, 3, 2));
    expect(f.handPosition, 2);
  });
}
