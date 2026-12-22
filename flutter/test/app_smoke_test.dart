import 'dart:convert';
import 'dart:io';

import 'package:chord_coach/app.dart';
import 'package:chord_coach/audio/note_player.dart';
import 'package:chord_coach/data/piano_fingering_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('코드를 고르고 베이스로 전환할 수 있다', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final repo = PianoFingeringRepository.fromJson(
      jsonDecode(File('assets/data/piano_fingerings.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    await tester.pumpWidget(
      ChordCoachApp(pianoFingerings: repo, player: SilentNotePlayer()),
    );

    expect(find.text('C'), findsWidgets);
    expect(find.textContaining('1번'), findsOneWidget);

    await tester.tap(find.text('마이너 7'));
    await tester.pump();
    expect(find.text('Cm7'), findsOneWidget);

    await tester.tap(find.text('베이스'));
    await tester.pump();
    expect(find.textContaining('베이스 아르페지오'), findsOneWidget);
  });
}
