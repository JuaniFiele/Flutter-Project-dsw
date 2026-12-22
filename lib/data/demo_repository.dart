import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';
import 'repository.dart';

/// Datos de demostración. Los equipos son reales; los jugadores, los eventos
/// y las estadísticas son inventados para mostrar la app funcionando.
class DemoRepository extends SportsRepository {
  final _rnd = Random(7);

  @override
  bool get isDemo => true;

  DateTime _today(int h, int m) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day, h, m);
  }

  DateTime _startedAgo(int minute) =>
      DateTime.now().subtract(Duration(minutes: minute + (minute > 45 ? 15 : 0)));

  static const _stats = ['Posesión (%)', 'Remates', 'Remates al arco', 'Córners', 'Faltas'];
  Map<String, List<int>> _s(List<List<int>> v) => {for (var i = 0; i < _stats.length; i++) _stats[i]: v[i]};

  @override
  Future<List<FootballMatch>> football() async {
    // Escudos genéricos con los colores de cada club (no son los escudos oficiales).
    const central = Team('Rosario Central', 'CAR', Color(0xFF1E4FA8), color2: Color(0xFFFFC72C), crest: Crest.stripes);
    const newells = Team("Newell's Old Boys", 'NOB', Color(0xFFC8102E), color2: Color(0xFF111111), crest: Crest.halves);
    const racing = Team('Racing Club', 'RAC', Color(0xFF6CB4E4), crest: Crest.stripes);
    const indep = Team('Independiente', 'IND', Color(0xFFC62828), crest: Crest.band);
    const estud = Team('Estudiantes', 'EDLP', Color(0xFFD32F2F), crest: Crest.stripes);
    const talleres = Team('Talleres', 'TAL', Color(0xFF0D2C6C), crest: Crest.stripes);
    const arsenal = Team('Arsenal', 'ARS', Color(0xFFDB0007), crest: Crest.band);
    const liverpool = Team('Liverpool', 'LIV', Color(0xFFB0102C), color2: Color(0xFF00B2A9), crest: Crest.solid);
    const city = Team('Manchester City', 'MCI', Color(0xFF6CABDD), color2: Color(0xFF1C2C5B), crest: Crest.solid);
    const chelsea = Team('Chelsea', 'CHE', Color(0xFF034694), crest: Crest.sash);
    const spurs = Team('Tottenham', 'TOT', Color(0xFFF2F2F2), color2: Color(0xFF132257), crest: Crest.band);
    const newcastle = Team('Newcastle', 'NEW', Color(0xFF1A1A1A), crest: Crest.stripes);
    const madrid = Team('Real Madrid', 'RMA', Color(0xFFF5F5F5), color2: Color(0xFFD4A537), crest: Crest.sash);
    const sevilla = Team('Sevilla', 'SEV', Color(0xFFF5F5F5), color2: Color(0xFFD71920), crest: Crest.band);
    const barca = Team('Barcelona', 'BAR', Color(0xFFA50044), color2: Color(0xFF004D98), crest: Crest.stripes);
    const atleti = Team('Atlético de Madrid', 'ATM', Color(0xFFCB3524), crest: Crest.stripes);

    const lpf = 'Liga Profesional · Argentina';
    const pl = 'Premier League · Inglaterra';
    const ll = 'LaLiga · España';

    return [
      FootballMatch(
        id: 'f1', league: lpf, home: central, away: newells,
        kickoff: _startedAgo(49), status: MatchStatus.live, minute: 49,
        events: const [
          MatchEvent(14, EventType.goal, true, 'M. Ruiz', 'Asist. T. Ojeda'),
          MatchEvent(31, EventType.yellow, false, 'F. Acosta'),
          MatchEvent(39, EventType.goal, false, 'J. Paredes', 'Asist. L. Vera'),
          MatchEvent(46, EventType.sub, false, 'N. Ibáñez', 'Sale F. Acosta'),
          MatchEvent(58, EventType.goal, true, 'E. Lucero', 'Asist. M. Ruiz'),
          MatchEvent(66, EventType.yellow, true, 'G. Molina'),
          MatchEvent(71, EventType.sub, true, 'P. Sosa', 'Sale T. Ojeda'),
          MatchEvent(79, EventType.red, false, 'D. Ferreyra'),
          MatchEvent(87, EventType.goal, true, 'P. Sosa', 'Asist. E. Lucero'),
        ],
        stats: _s([[56, 44], [15, 9], [7, 3], [6, 3], [12, 16]]),
      ),
      FootballMatch(
        id: 'f2', league: lpf, home: racing, away: indep,
        kickoff: _today(15, 0), status: MatchStatus.finished, minute: 90,
        events: const [
          MatchEvent(22, EventType.goal, true, 'S. Medina', 'Asist. A. Ríos'),
          MatchEvent(48, EventType.goal, false, 'C. Benítez'),
          MatchEvent(61, EventType.yellow, false, 'R. Godoy'),
          MatchEvent(83, EventType.goal, true, 'A. Ríos', 'Asist. S. Medina'),
        ],
        stats: _s([[51, 49], [13, 10], [5, 4], [7, 4], [14, 13]]),
      ),
      FootballMatch(
        id: 'f3', league: lpf, home: estud, away: talleres,
        kickoff: _today(21, 30),
        stats: _s([[50, 50], [0, 0], [0, 0], [0, 0], [0, 0]]),
      ),
      FootballMatch(
        id: 'f4', league: pl, home: arsenal, away: liverpool,
        kickoff: _startedAgo(38), status: MatchStatus.live, minute: 38,
        events: const [
          MatchEvent(9, EventType.goal, false, 'K. Owens', 'Asist. R. Hale'),
          MatchEvent(27, EventType.yellow, true, 'B. Carter'),
          MatchEvent(44, EventType.goal, true, 'D. Price', 'Asist. B. Carter'),
          MatchEvent(68, EventType.goal, true, 'D. Price'),
          MatchEvent(74, EventType.sub, false, 'M. Doyle', 'Sale K. Owens'),
        ],
        stats: _s([[47, 53], [12, 14], [6, 5], [5, 6], [10, 8]]),
      ),
      FootballMatch(
        id: 'f5', league: pl, home: city, away: chelsea,
        kickoff: _today(22, 0),
        stats: _s([[50, 50], [0, 0], [0, 0], [0, 0], [0, 0]]),
      ),
      FootballMatch(
        id: 'f6', league: pl, home: spurs, away: newcastle,
        kickoff: _today(12, 30), status: MatchStatus.finished, minute: 90,
        events: const [
          MatchEvent(55, EventType.goal, false, 'J. Wells'),
          MatchEvent(90, EventType.goal, true, 'H. Shaw', 'Asist. T. Lane'),
        ],
        stats: _s([[58, 42], [16, 8], [5, 3], [9, 2], [9, 12]]),
      ),
      FootballMatch(
        id: 'f7', league: ll, home: barca, away: atleti,
        kickoff: _startedAgo(45), status: MatchStatus.halftime, minute: 45,
        events: const [
          MatchEvent(33, EventType.goal, true, 'P. Serra', 'Asist. J. Vidal'),
          MatchEvent(41, EventType.yellow, false, 'Á. Navarro'),
          MatchEvent(62, EventType.goal, false, 'Á. Navarro'),
        ],
        stats: _s([[63, 37], [14, 7], [6, 2], [8, 3], [8, 15]]),
      ),
      FootballMatch(
        id: 'f8', league: ll, home: madrid, away: sevilla,
        kickoff: _today(14, 0), status: MatchStatus.finished, minute: 90,
        events: const [
          MatchEvent(18, EventType.goal, true, 'L. Herrera'),
          MatchEvent(52, EventType.goal, true, 'M. Castro', 'Asist. L. Herrera'),
          MatchEvent(77, EventType.goal, true, 'L. Herrera'),
        ],
        stats: _s([[60, 40], [18, 6], [9, 2], [7, 2], [7, 11]]),
      ),
    ];
  }

  List<int> _quarters(int n, int base) =>
      List.generate(n, (_) => base + _rnd.nextInt(10));

  @override
  Future<List<BasketballGame>> basketball() async {
    const lakers = Team('Los Angeles Lakers', 'LAL', Color(0xFF552583), color2: Color(0xFFFDB927), crest: Crest.round);
    const celtics = Team('Boston Celtics', 'BOS', Color(0xFF007A33), color2: Color(0xFFFFFFFF), crest: Crest.round);
    const warriors = Team('Golden State Warriors', 'GSW', Color(0xFF1D428A), color2: Color(0xFFFFC72C), crest: Crest.round);
    const nuggets = Team('Denver Nuggets', 'DEN', Color(0xFF0E2240), color2: Color(0xFFFEC524), crest: Crest.round);
    const knicks = Team('New York Knicks', 'NYK', Color(0xFFF58426), color2: Color(0xFF006BB6), crest: Crest.round);
    const bulls = Team('Chicago Bulls', 'CHI', Color(0xFFCE1141), color2: Color(0xFF111111), crest: Crest.round);
    const heat = Team('Miami Heat', 'MIA', Color(0xFF98002E), color2: Color(0xFFF9A01B), crest: Crest.round);
    const bucks = Team('Milwaukee Bucks', 'MIL', Color(0xFF00471B), color2: Color(0xFFEEE1C6), crest: Crest.round);

    return [
      BasketballGame(
        id: 'b1', home: lakers, away: celtics, tipoff: _today(20, 0),
        status: MatchStatus.live, quarter: 3, clock: 412,
        homeQ: [28, 24, 14], awayQ: [25, 29, 11],
      ),
      BasketballGame(
        id: 'b2', home: heat, away: bucks, tipoff: _today(19, 30),
        status: MatchStatus.live, quarter: 2, clock: 158,
        homeQ: [27, 19], awayQ: [22, 23],
      ),
      BasketballGame(
        id: 'b3', home: warriors, away: nuggets, tipoff: _today(17, 0),
        status: MatchStatus.finished, quarter: 4, clock: 0,
        homeQ: _quarters(4, 24), awayQ: _quarters(4, 25),
      ),
      BasketballGame(id: 'b4', home: knicks, away: bulls, tipoff: _today(22, 30)),
    ];
  }

  @override
  Future<F1Data> formula1() async {
    const mclaren = Color(0xFFFF8000), redbull = Color(0xFF3671C6), ferrari = Color(0xFFE8002D);
    const mercedes = Color(0xFF27F4D2), alpine = Color(0xFF0093CC), aston = Color(0xFF229971);
    final y = DateTime.now().year;
    return F1Data(y, const [
      Driver('Lando Norris', 'McLaren', mclaren, 412, 7),
      Driver('Max Verstappen', 'Red Bull Racing', redbull, 398, 6),
      Driver('Charles Leclerc', 'Ferrari', ferrari, 341, 4),
      Driver('Oscar Piastri', 'McLaren', mclaren, 330, 3),
      Driver('George Russell', 'Mercedes', mercedes, 274, 2),
      Driver('Lewis Hamilton', 'Ferrari', ferrari, 251, 1),
      Driver('Fernando Alonso', 'Aston Martin', aston, 112, 0),
      Driver('Franco Colapinto', 'Alpine', alpine, 64, 0),
    ], [
      Race('GP de São Paulo', 'Interlagos', DateTime(y, 11, 8), const ['L. Norris', 'M. Verstappen', 'C. Leclerc']),
      Race('GP de Las Vegas', 'Las Vegas Strip', DateTime(y, 11, 21), const ['M. Verstappen', 'O. Piastri', 'L. Norris']),
      Race('GP de Qatar', 'Lusail', DateTime(y, 11, 29), const ['C. Leclerc', 'L. Norris', 'G. Russell']),
      Race('GP de Abu Dhabi', 'Yas Marina', DateTime(y, 12, 6), const ['L. Norris', 'M. Verstappen', 'O. Piastri']),
      Race('GP de Australia', 'Albert Park', DateTime(y + 1, 3, 7)),
    ]);
  }
}
