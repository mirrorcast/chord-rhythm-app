import 'package:chord_coach/models/chord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('C 메이저 기본형은 C4 E4 G4', () {
    const c = Chord(rootPitchClass: 0, quality: ChordQuality.major);
    expect(c.midiNotes(), [60, 64, 67]);
    expect(c.symbol, 'C');
  });

  test('전위는 맨 아래 음을 한 옥타브 올린다', () {
    const c1 = Chord(
      rootPitchClass: 0,
      quality: ChordQuality.major,
      inversion: 1,
    );
    expect(c1.midiNotes(), [64, 67, 72]);
    expect(c1.symbol, 'C/E');
    const c2 = Chord(
      rootPitchClass: 0,
      quality: ChordQuality.major,
      inversion: 2,
    );
    expect(c2.midiNotes(), [67, 72, 76]);
  });

  test('7화음은 4음, 3전위까지 있다', () {
    const g7 = Chord(
      rootPitchClass: 7,
      quality: ChordQuality.dominant7,
      inversion: 3,
    );
    expect(g7.midiNotes(), [77, 79, 83, 86]);
    expect(g7.symbol, 'G7/F');
  });

  test('maxMidi를 넘으면 한 옥타브 내린다', () {
    const b = Chord(
      rootPitchClass: 11,
      quality: ChordQuality.major7,
      inversion: 3,
    );
    final notes = b.midiNotes(maxMidi: 83);
    expect(notes.last, lessThanOrEqualTo(83));
  });

  test('3화음에서 7화음 전위를 고르면 copyWith가 기본형으로 되돌린다', () {
    const c = Chord(
      rootPitchClass: 0,
      quality: ChordQuality.major7,
      inversion: 3,
    );
    expect(c.copyWith(quality: ChordQuality.major).inversion, 0);
  });
}
