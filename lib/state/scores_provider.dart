import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/repository.dart';
import '../models.dart';

/// Estado de la app: carga los datos y los mantiene actualizados.
/// En modo demo simula el avance de los partidos en vivo; con la API real
/// vuelve a consultar cada minuto.
class ScoresProvider with ChangeNotifier {
  final SportsRepository repo;
  ScoresProvider(this.repo);

  List<FootballMatch> football = [];
  List<BasketballGame> basketball = [];
  F1Data? f1;
  bool loading = true;
  String? error;

  Timer? _timer;
  final _rnd = Random(11);
  final _halftimeTicks = <String, int>{};

  bool get isDemo => repo.isDemo;
  int get liveCount =>
      football.where((m) => m.isLive).length + basketball.where((g) => g.isLive).length;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await Future.wait([repo.football(), repo.basketball(), repo.formula1()]);
      football = r[0] as List<FootballMatch>;
      basketball = r[1] as List<BasketballGame>;
      f1 = r[2] as F1Data;
    } catch (e) {
      error = '$e';
    }
    loading = false;
    notifyListeners();

    _timer?.cancel();
    _timer = isDemo
        ? Timer.periodic(const Duration(milliseconds: 1500), (_) => tick())
        : Timer.periodic(const Duration(minutes: 1), (_) => load());
  }

  Future<void> loadDetails(FootballMatch m) async {
    await repo.loadMatchDetails(m);
    notifyListeners();
  }

  /// Un "minuto" de la simulación.
  @visibleForTesting
  void tick() {
    final now = DateTime.now();
    for (final m in football) {
      if (m.status == MatchStatus.halftime) {
        final t = (_halftimeTicks[m.id] ?? 0) + 1;
        _halftimeTicks[m.id] = t;
        if (t >= 4) {
          m.status = MatchStatus.live;
          m.minute = 46;
        }
        continue;
      }
      if (m.status != MatchStatus.live) continue;
      final before = m.homeGoals + m.awayGoals;
      m.minute++;
      if (m.homeGoals + m.awayGoals > before) m.lastGoalAt = now;
      if (m.minute == 45) {
        m.status = MatchStatus.halftime;
      } else if (m.minute >= 90) {
        m.status = MatchStatus.finished;
      }
    }

    for (final g in basketball) {
      if (g.status != MatchStatus.live) continue;
      while (g.homeQ.length < g.quarter) {
        g.homeQ.add(0);
      }
      while (g.awayQ.length < g.quarter) {
        g.awayQ.add(0);
      }
      if (_rnd.nextDouble() < 0.7) {
        final home = _rnd.nextBool();
        final pts = _rnd.nextDouble() < 0.3 ? 3 : 2;
        (home ? g.homeQ : g.awayQ)[g.quarter - 1] += pts;
        g.lastScoreAt = now;
        g.lastScoreHome = home;
      }
      g.clock -= 24;
      if (g.clock <= 0) {
        if (g.quarter < 4) {
          g.quarter++;
          g.clock = 720;
        } else {
          g.clock = 0;
          g.status = MatchStatus.finished;
        }
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
