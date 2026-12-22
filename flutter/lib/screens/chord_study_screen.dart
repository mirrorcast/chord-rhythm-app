import 'package:material_ui/material_ui.dart';

import '../audio/note_player.dart';
import '../data/piano_fingering_repository.dart';
import '../models/bass_fingering.dart';
import '../models/chord.dart';
import '../models/note.dart';
import '../widgets/bass_fretboard.dart';
import '../widgets/piano_keyboard.dart';

/// 코드를 고르면 피아노 운지 또는 베이스 운지를 보여주는 학습 화면.
class ChordStudyScreen extends StatefulWidget {
  const ChordStudyScreen({
    super.key,
    required this.pianoFingerings,
    required this.player,
    this.bassCalculator = const BassFingeringCalculator(),
  });

  final PianoFingeringRepository pianoFingerings;
  final BassFingeringCalculator bassCalculator;
  final NotePlayer player;

  @override
  State<ChordStudyScreen> createState() => _ChordStudyScreenState();
}

class _ChordStudyScreenState extends State<ChordStudyScreen> {
  Instrument _instrument = Instrument.piano;
  Chord _chord = const Chord(rootPitchClass: 0, quality: ChordQuality.major);
  Hand _hand = Hand.right;

  static const _handColors = {
    Hand.right: Color(0xFF1E88E5),
    Hand.left: Color(0xFFE53935),
  };
  static const _rootColor = Color(0xFFE53935);
  static const _toneColor = Color(0xFF1E88E5);

  static const _fingerNames = ['개방현', '검지', '중지', '약지', '새끼'];

  void _update(Chord chord) => setState(() => _chord = chord);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('코드 운지 학습'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<Instrument>(
              segments: const [
                ButtonSegment(
                  value: Instrument.piano,
                  label: Text('피아노'),
                  icon: Icon(Icons.piano),
                ),
                ButtonSegment(
                  value: Instrument.bass,
                  label: Text('베이스'),
                  icon: Icon(Icons.music_note),
                ),
              ],
              selected: {_instrument},
              onSelectionChanged: (s) => setState(() => _instrument = s.first),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ChordHeader(chord: _chord),
                  const SizedBox(height: 16),
                  Text('근음', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var pc = 0; pc < 12; pc++)
                        ChoiceChip(
                          label: Text(Note.pitchClassNames[pc]),
                          selected: _chord.rootPitchClass == pc,
                          onSelected: (_) =>
                              _update(_chord.copyWith(rootPitchClass: pc)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('코드 종류', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final q in ChordQuality.values)
                        ChoiceChip(
                          label: Text(q.koreanName),
                          selected: _chord.quality == q,
                          onSelected: (_) =>
                              _update(_chord.copyWith(quality: q)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('전위', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: [
                      for (var i = 0; i < _chord.quality.inversionCount; i++)
                        ButtonSegment(
                          value: i,
                          label: Text(i == 0 ? '기본형' : '$i전위'),
                        ),
                    ],
                    selected: {_chord.inversion},
                    onSelectionChanged: (s) =>
                        _update(_chord.copyWith(inversion: s.first)),
                  ),
                  if (_instrument == Instrument.piano) ...[
                    const SizedBox(height: 16),
                    Text('손', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<Hand>(
                      segments: [
                        for (final h in Hand.values)
                          ButtonSegment(value: h, label: Text(h.koreanName)),
                      ],
                      selected: {_hand},
                      onSelectionChanged: (s) =>
                          setState(() => _hand = s.first),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _instrument == Instrument.piano
                      ? _pianoDetails(theme)
                      : _bassDetails(theme),
                ],
              ),
            ),
            SizedBox(
              height: 180,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: _instrument == Instrument.piano
                    ? _pianoView()
                    : _bassView(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- 피아노 ----------

  Widget _pianoView() {
    final f = widget.pianoFingerings.fingeringFor(_chord, _hand);
    final color = _handColors[_hand]!;
    return PianoKeyboard(
      key: const ValueKey('piano'),
      startMidi: 48,
      endMidi: 83,
      highlights: {
        for (final e in f.fingerByNote.entries)
          e.key: KeyHighlight(color: color, label: '${e.value}'),
      },
      onKeyDown: (m) => widget.player.noteOn(Instrument.piano, m),
      onKeyUp: (m) => widget.player.noteOff(Instrument.piano, m),
    );
  }

  Widget _pianoDetails(ThemeData theme) {
    final f = widget.pianoFingerings.fingeringFor(_chord, _hand);
    final rows = [
      for (var i = 0; i < f.notes.length; i++)
        '${Note.nameWithOctave(f.notes[i])} → ${f.fingers[i]}번',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_hand.koreanName} 운지 (1=엄지 … 5=새끼)',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Text(rows.join('   ')),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () =>
                      widget.player.playNotes(Instrument.piano, f.notes),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('함께 치기'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => widget.player.playNotes(
                    Instrument.piano,
                    f.notes,
                    gap: const Duration(milliseconds: 250),
                  ),
                  icon: const Icon(Icons.graphic_eq),
                  label: const Text('한 음씩'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------- 베이스 ----------

  Widget _bassView() {
    final f = widget.bassCalculator.fingeringFor(_chord);
    return BassFretboard(
      key: const ValueKey('bass'),
      markers: [
        for (final p in f.positions)
          FretMarker(
            string: p.string,
            fret: p.fret,
            color: p.chordToneIndex == 0 ? _rootColor : _toneColor,
            label: p.fret == 0 ? '0' : '${p.finger}',
          ),
      ],
      onTap: (s, fret) {
        final midi = standardBassTuning[s] + fret;
        widget.player.playNotes(Instrument.bass, [
          midi,
        ], hold: const Duration(milliseconds: 600));
      },
    );
  }

  Widget _bassDetails(ThemeData theme) {
    final f = widget.bassCalculator.fingeringFor(_chord);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '베이스 아르페지오 (${f.handPosition}프렛 포지션, 한 손가락 한 프렛)',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            for (final p in f.positions)
              Text(
                '${Note.name(p.midi)}: ${standardBassStringNames[p.string]}줄 '
                '${p.fret == 0 ? '개방' : '${p.fret}프렛'} · '
                '${_fingerNames[p.finger]}'
                '${p.finger == 0 ? '' : '(${p.finger})'}',
              ),
            const SizedBox(height: 8),
            Text('빨강 = 근음, 파랑 = 나머지 구성음', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => widget.player.playNotes(
                Instrument.bass,
                [for (final p in f.positions) p.midi],
                gap: const Duration(milliseconds: 350),
                hold: const Duration(milliseconds: 500),
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('아르페지오 듣기'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChordHeader extends StatelessWidget {
  const _ChordHeader({required this.chord});
  final Chord chord;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(chord.symbol, style: t.displaySmall),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${chord.rootName} ${chord.quality.koreanName} · '
            '${chord.inversionLabel}\n구성음: ${chord.toneNames.join(' ')}',
            style: t.bodyMedium,
          ),
        ),
      ],
    );
  }
}
