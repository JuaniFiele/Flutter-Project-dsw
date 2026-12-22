import 'package:flutter/material.dart';

/// Diseño del escudo genérico (la demo no usa escudos reales).
enum Crest { solid, stripes, halves, band, sash, round }

class Team {
  final String name;
  final String short;
  final Color color;
  final Color color2;
  final Crest crest;

  /// Escudo real que informa la API (en modo demo es null).
  final String? logoUrl;

  const Team(this.name, this.short, this.color,
      {this.color2 = const Color(0xFFFFFFFF), this.crest = Crest.solid, this.logoUrl});
}

// ───────────── Fútbol ─────────────

enum MatchStatus { scheduled, live, halftime, finished }

enum EventType { goal, yellow, red, sub }

class MatchEvent {
  final int minute;
  final EventType type;
  final bool home;
  final String player;
  final String? detail; // asistencia o jugador que sale
  const MatchEvent(this.minute, this.type, this.home, this.player, [this.detail]);
}

class FootballMatch {
  final String id;
  final String league;
  final Team home;
  final Team away;
  final DateTime kickoff;
  MatchStatus status;
  int minute;
  List<MatchEvent> events;

  /// Estadísticas al final del partido: nombre → [local, visitante].
  Map<String, List<int>> stats;

  /// Marcador informado por la API (si viene de la API real).
  int? apiHome, apiAway;

  /// Momento en que se vio el último gol, para resaltarlo.
  DateTime? lastGoalAt;

  FootballMatch({
    required this.id,
    required this.league,
    required this.home,
    required this.away,
    required this.kickoff,
    this.status = MatchStatus.scheduled,
    this.minute = 0,
    this.events = const [],
    this.stats = const {},
    this.apiHome,
    this.apiAway,
  });

  bool get isLive => status == MatchStatus.live || status == MatchStatus.halftime;

  List<MatchEvent> get visibleEvents {
    if (status == MatchStatus.scheduled) return [];
    if (status == MatchStatus.finished) return events;
    return events.where((e) => e.minute <= minute).toList();
  }

  int _goals(bool home) =>
      visibleEvents.where((e) => e.type == EventType.goal && e.home == home).length;

  int get homeGoals => apiHome ?? _goals(true);
  int get awayGoals => apiAway ?? _goals(false);

  /// Estadística ajustada al minuto actual (la posesión no se escala).
  List<int> statAt(String name) {
    final v = stats[name]!;
    if (status == MatchStatus.finished || name.startsWith('Posesión')) return v;
    final f = (minute / 90).clamp(0.0, 1.0);
    return [(v[0] * f).round(), (v[1] * f).round()];
  }
}

// ───────────── Básquet ─────────────

class BasketballGame {
  final String id;
  final Team home;
  final Team away;
  final DateTime tipoff;
  MatchStatus status;
  int quarter; // 1..4
  int clock; // segundos que quedan en el cuarto
  List<int> homeQ;
  List<int> awayQ;
  DateTime? lastScoreAt;
  bool lastScoreHome = true;

  BasketballGame({
    required this.id,
    required this.home,
    required this.away,
    required this.tipoff,
    this.status = MatchStatus.scheduled,
    this.quarter = 1,
    this.clock = 720,
    List<int>? homeQ,
    List<int>? awayQ,
  })  : homeQ = homeQ ?? [],
        awayQ = awayQ ?? [];

  int get homePts => homeQ.fold(0, (a, b) => a + b);
  int get awayPts => awayQ.fold(0, (a, b) => a + b);
  bool get isLive => status == MatchStatus.live || status == MatchStatus.halftime;

  String get clockText {
    final m = (clock ~/ 60).toString().padLeft(2, '0');
    final s = (clock % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

// ───────────── Fórmula 1 ─────────────

class Driver {
  final String name;
  final String team;
  final Color color;
  final int points;
  final int wins;
  const Driver(this.name, this.team, this.color, this.points, this.wins);
}

class Race {
  final String name;
  final String circuit;
  final DateTime date;
  final List<String> podium; // vacío si todavía no se corrió
  const Race(this.name, this.circuit, this.date, [this.podium = const []]);
  bool get done => podium.isNotEmpty;
}

class F1Data {
  final int season;
  final List<Driver> drivers;
  final List<Race> races;
  const F1Data(this.season, this.drivers, this.races);
}
