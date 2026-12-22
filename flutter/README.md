# 코드 운지 학습 (chord_coach)

피아노와 베이스기타의 코드 운지를 보여 주는 Flutter 교육용 앱의 뼈대입니다.

## 지금 들어 있는 것

- **코드 이론** (`lib/models/chord.dart`): 근음 12개 × 11종류(메이저, 마이너, dim, aug, sus2, sus4, 7, maj7, m7, m7♭5, dim7) × 전위
- **피아노 운지** (`assets/data/piano_fingerings.json`): 오른손/왼손 손가락 번호(1=엄지 … 5=새끼).
  규칙으로 계산하지 않고 데이터로 둡니다. JSON만 고치면 앱에 반영되고, `overrides`로 코드별 예외를 넣을 수 있습니다.
- **베이스 운지** (`lib/models/bass_fingering.dart`): 4현 표준 튜닝(E A D G), "한 손가락 한 프렛" 방식의 아르페지오.
  베이스는 코드를 한 음씩 치므로 규칙으로 위치를 계산합니다 (근음은 E줄 또는 A줄, 검지·중지로 시작하는 모양 선호, 개방현은 피함).
- **화면**: 근음·코드 종류·전위 선택, 피아노 건반(CustomPainter)과 베이스 지판(CustomPainter), 악기 전환, 건반·지판 터치로 소리 내기
- **소리** (`lib/audio/note_player.dart`): flutter_midi_pro + General MIDI 사운드폰트. 피아노는 GM 0번, 베이스는 GM 33번.
- **테스트**: 모든 코드·전위·손 조합에 운지가 있는지, 베이스 위치의 음높이·손가락이 맞는지 검사합니다.

## 실행 방법

1. [Flutter 설치](https://docs.flutter.dev/get-started/install) (이 뼈대는 Flutter 3.50.3 stable로 확인했습니다)
2. `assets/soundfonts/gm.sf2` 에 사운드폰트를 넣습니다 (없으면 무음으로 실행). 자세한 건 `assets/soundfonts/README.md`.
3. 터미널에서:

```bash
flutter pub get
flutter test        # 테스트
flutter run         # 연결된 안드로이드 폰이나 에뮬레이터에서 실행
```

## 폴더 구조

```
lib/
  main.dart                 앱 시작 (운지 데이터·소리 준비)
  app.dart                  MaterialApp
  models/                   코드, 음이름, 피아노·베이스 운지 모델
  data/                     운지 JSON 읽기
  audio/                    소리 재생 (flutter_midi_pro)
  widgets/                  피아노 건반, 베이스 지판
  screens/                  코드 학습 화면
assets/data/                piano_fingerings.json
assets/soundfonts/          gm.sf2 넣는 곳
test/                       단위·위젯 테스트
```

## 확인이 필요한 것

- 피아노·베이스 운지는 일반적인 교육용 기본값입니다. 선생님 검수를 받아 JSON(피아노)과 점수 규칙(베이스)을 다듬어 주세요.
- 실제 기기에서 소리 지연을 꼭 확인하세요. 끊기면 `MidiProNotePlayer`의 `bufferSize`를 늘립니다.

## 다음 단계 제안

1. 퀴즈 모드 (듣고 맞히기, 보고 누르기)
2. USB/블루투스 MIDI 키보드 입력으로 실제 연주 판정
3. 2단계: 악보 사진 → 서버 OMR(homr) → MusicXML 재생
