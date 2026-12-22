import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_midi_pro/flutter_midi_pro.dart';

/// 소리를 낼 악기.
enum Instrument {
  /// General MIDI 0번: Acoustic Grand Piano
  piano(channel: 0, program: 0),

  /// General MIDI 33번: Electric Bass (finger)
  bass(channel: 1, program: 33);

  const Instrument({required this.channel, required this.program});
  final int channel;
  final int program;
}

/// 음 재생 인터페이스. 테스트와 사운드폰트가 없을 때는 [SilentNotePlayer].
abstract class NotePlayer {
  Future<void> init();
  void noteOn(Instrument instrument, int midi, {int velocity = 100});
  void noteOff(Instrument instrument, int midi);

  /// 여러 음을 [gap] 간격으로 차례로 (gap=0이면 동시에) 울리고 [hold] 뒤에 끈다.
  Future<void> playNotes(
    Instrument instrument,
    List<int> notes, {
    Duration gap = Duration.zero,
    Duration hold = const Duration(milliseconds: 1200),
  }) async {
    for (final n in notes) {
      noteOn(instrument, n);
      if (gap > Duration.zero) await Future<void>.delayed(gap);
    }
    await Future<void>.delayed(hold);
    for (final n in notes) {
      noteOff(instrument, n);
    }
  }

  Future<void> dispose() async {}
}

class SilentNotePlayer extends NotePlayer {
  @override
  Future<void> init() async {}
  @override
  void noteOn(Instrument instrument, int midi, {int velocity = 100}) {}
  @override
  void noteOff(Instrument instrument, int midi) {}
}

/// flutter_midi_pro + General MIDI 사운드폰트로 소리를 낸다.
///
/// [soundfontAsset] 에 GM 사운드폰트(.sf2)를 넣어야 소리가 난다.
/// 파일이 없으면 조용히 무음으로 동작한다 (assets/soundfonts/README.md 참고).
class MidiProNotePlayer extends NotePlayer {
  MidiProNotePlayer({this.soundfontAsset = 'assets/soundfonts/gm.sf2'});

  final String soundfontAsset;
  final MidiPro _midi = MidiPro();
  int? _sfId;

  bool get isReady => _sfId != null;

  @override
  Future<void> init() async {
    try {
      await rootBundle.load(soundfontAsset); // 없으면 여기서 예외
    } catch (_) {
      debugPrint('사운드폰트 없음: $soundfontAsset — 무음으로 실행합니다.');
      return;
    }
    // bufferSize 가 작을수록 지연이 짧다. 끊기는 기기에서는 늘린다.
    await _midi.init(bufferSize: 128);
    final id = await _midi.loadSoundfontAsset(
      assetPath: soundfontAsset,
      bank: 0,
      program: Instrument.piano.program,
    );
    for (final inst in Instrument.values) {
      await _midi.selectInstrument(
        sfId: id,
        channel: inst.channel,
        bank: 0,
        program: inst.program,
      );
    }
    _sfId = id;
  }

  @override
  void noteOn(Instrument instrument, int midi, {int velocity = 100}) {
    final id = _sfId;
    if (id == null) return;
    unawaited(
      _midi.playNote(
        sfId: id,
        channel: instrument.channel,
        key: midi,
        velocity: velocity,
      ),
    );
  }

  @override
  void noteOff(Instrument instrument, int midi) {
    final id = _sfId;
    if (id == null) return;
    unawaited(_midi.stopNote(sfId: id, channel: instrument.channel, key: midi));
  }

  @override
  Future<void> dispose() async {
    if (_midi.isInitialized) await _midi.dispose();
  }
}
