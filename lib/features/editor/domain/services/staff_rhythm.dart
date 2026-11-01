import '../entities/measure.dart';
import '../entities/note.dart';
import '../entities/instrument.dart';

/// Один непрерывный отрезок голоса, выраженный в тиках от начала такта.
/// Пустой [notes] означает паузу. Если onset ноты раньше [tick], renderer
/// рисует продолжение с лигой, а не дополнительный удар.
class StaffToken {
  const StaffToken(this.tick, this.duration, this.notes);
  final int tick;
  final int duration;
  final List<DrumNote> notes;
  bool get isRest => notes.isEmpty;
  bool get triplet => [640, 320, 160, 80, 40].contains(duration);
  bool get dotted => [1440, 720, 360, 180].contains(duration);
  int get baseDuration => triplet
      ? duration * 3 ~/ 2
      : dotted
      ? duration * 2 ~/ 3
      : duration;
  int get beams => switch (baseDuration) {
    >= 960 => 0,
    >= 480 => 1,
    >= 240 => 2,
    >= 120 => 3,
    _ => 4,
  };
}

/// Two complete rhythmic voices. Boundaries include every onset and release;
/// sustained heads are tied, so a shorter simultaneous note is not lengthened.
abstract final class StaffRhythm {
  static final _cache = Expando<Map<DrumVoice, List<StaffToken>>>();

  /// Полная последовательность без временных пробелов: сумма duration равна
  /// длине такта. Кэш привязан к immutable Measure и освобождается вместе с ним.
  static List<StaffToken> voice(Measure bar, DrumVoice voice) {
    final voices = _cache[bar] ??= {};
    return voices.putIfAbsent(
      voice,
      () => List.unmodifiable(_buildVoice(bar, voice)),
    );
  }

  static List<StaffToken> _buildVoice(Measure bar, DrumVoice voice) {
    final notes = bar.notes
        .where((n) => DrumKit.requireById(n.instrumentId).voice == voice)
        .toList();
    final boundaries = <int>{
      0,
      bar.lengthTicks,
      for (final n in notes) ...[n.tick, n.endTick],
      for (
        var t = bar.timeSignature.pulseTicks;
        t < bar.lengthTicks;
        t += bar.timeSignature.pulseTicks
      )
        t,
    }.toList()..sort();
    final result = <StaffToken>[];
    const values = [
      1440,
      960,
      720,
      640,
      480,
      360,
      320,
      240,
      180,
      160,
      120,
      80,
      60,
      40,
    ];
    for (var i = 0; i < boundaries.length - 1; i++) {
      var tick = boundaries[i];
      final end = boundaries[i + 1];
      while (tick < end) {
        final remaining = end - tick;
        final duration = values.firstWhere(
          (v) => v <= remaining && tick % v == 0,
          orElse: () => remaining,
        );
        result.add(
          StaffToken(
            tick,
            duration,
            notes.where((n) => n.tick <= tick && n.endTick > tick).toList(),
          ),
        );
        tick += duration;
      }
    }
    return result;
  }

  // Half-space offsets from the top (F5) staff line. Cymbals sit above drums.
  static int position(String id) => switch (id) {
    'hi-hat' || 'closed-hi-hat' || 'open-hi-hat' => -2,
    'crash' || 'splash' => -4,
    'china' => -3,
    'ride' || 'ride-bell' => 0,
    'cowbell' => -1,
    'high-tom' => 1,
    'mid-tom' => 2,
    'snare' => 3,
    'low-tom' => 5,
    'kick' => 7,
    'pedal-hi-hat' => 9,
    _ => 3,
  };
}
