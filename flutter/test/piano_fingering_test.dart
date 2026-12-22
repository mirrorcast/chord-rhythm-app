import 'dart:convert';
import 'dart:io';

import 'package:chord_coach/data/piano_fingering_repository.dart';
import 'package:chord_coach/models/chord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = PianoFingeringRepository.fromJson(
    jsonDecode(File('assets/data/piano_fingerings.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('모든 코드·전위·손에 운지가 있고 건반 범위 안에 있다', () {
    for (var pc = 0; pc < 12; pc++) {
      for (final q in ChordQuality.values) {
        for (var inv = 0; inv < q.inversionCount; inv++) {
          for (final hand in Hand.values) {
            final chord = Chord(rootPitchClass: pc, quality: q, inversion: inv);
            final f = repo.fingeringFor(chord, hand);
            expect(f.notes.length, q.noteCount);
            expect(f.notes.first, greaterThanOrEqualTo(48));
            expect(f.notes.last, lessThanOrEqualTo(83));
            // 오른손은 손가락 번호가 올라가고, 왼손은 내려간다
            for (var i = 1; i < f.fingers.length; i++) {
              if (hand == Hand.right) {
                expect(f.fingers[i], greaterThan(f.fingers[i - 1]));
              } else {
                expect(f.fingers[i], lessThan(f.fingers[i - 1]));
              }
            }
          }
        }
      }
    }
  });

  test('C 메이저 기본형 오른손은 1-3-5, 왼손은 5-3-1', () {
    const c = Chord(rootPitchClass: 0, quality: ChordQuality.major);
    expect(repo.fingeringFor(c, Hand.right).fingers, [1, 3, 5]);
    expect(repo.fingeringFor(c, Hand.left).fingers, [5, 3, 1]);
  });

  test('overrides가 기본값보다 우선한다', () {
    const csus4 = Chord(rootPitchClass: 0, quality: ChordQuality.sus4);
    expect(repo.fingeringFor(csus4, Hand.right).fingers, [1, 4, 5]);
  });
}
