import 'package:flutter_test/flutter_test.dart';
import 'package:sports_live_scores/data/demo_repository.dart';
import 'package:sports_live_scores/models.dart';
import 'package:sports_live_scores/state/scores_provider.dart';

void main() {
  test('la demo carga los tres deportes', () async {
    final p = ScoresProvider(DemoRepository());
    await p.load();
    expect(p.football, isNotEmpty);
    expect(p.basketball, isNotEmpty);
    expect(p.f1!.drivers, isNotEmpty);
    expect(p.liveCount, greaterThan(0));
    p.dispose();
  });

  test('un partido en vivo avanza y suma los goles de sus eventos', () async {
    final p = ScoresProvider(DemoRepository());
    await p.load();
    final clasico = p.football.firstWhere((m) => m.id == 'f1');
    expect(clasico.minute, 49);
    expect([clasico.homeGoals, clasico.awayGoals], [1, 1]);

    for (var i = 0; i < 9; i++) {
      p.tick();
    }
    expect(clasico.minute, 58);
    expect(clasico.homeGoals, 2); // gol de E. Lucero al 58'
    expect(clasico.lastGoalAt, isNotNull);

    for (var i = 0; i < 40; i++) {
      p.tick();
    }
    expect(clasico.status, MatchStatus.finished);
    expect([clasico.homeGoals, clasico.awayGoals], [3, 1]);
    p.dispose();
  });

  test('el entretiempo pausa el partido y después sigue en el 46', () async {
    final p = ScoresProvider(DemoRepository());
    await p.load();
    final m = p.football.firstWhere((m) => m.status == MatchStatus.halftime);
    for (var i = 0; i < 4; i++) {
      p.tick();
    }
    expect(m.status, MatchStatus.live);
    expect(m.minute, 46);
    p.dispose();
  });
}
