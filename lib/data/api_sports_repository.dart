import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models.dart';
import 'repository.dart';

/// Datos reales de API-Sports (fútbol, NBA y Fórmula 1).
/// Cada consulta usa la clave que se pasa al compilar con --dart-define.
class ApiSportsRepository extends SportsRepository {
  final String apiKey;
  ApiSportsRepository(this.apiKey);

  @override
  bool get isDemo => false;

  static const _palette = [
    Color(0xFF6366F1), Color(0xFFEF4444), Color(0xFF10B981), Color(0xFFF59E0B),
    Color(0xFF3B82F6), Color(0xFFEC4899), Color(0xFF14B8A6), Color(0xFF8B5CF6),
  ];

  Team _team(String name, {String? code, String? logo}) {
    final short = code ??
        name.split(' ').where((w) => w.isNotEmpty).take(3).map((w) => w[0]).join().toUpperCase();
    return Team(name, short, _palette[name.hashCode.abs() % _palette.length],
        logoUrl: (logo == null || logo.isEmpty) ? null : logo);
  }

  Future<List<dynamic>> _get(String host, String path) async {
    final res = await http.get(Uri.parse('https://$host$path'), headers: {'x-apisports-key': apiKey});
    if (res.statusCode != 200) {
      throw Exception('API-Sports respondió ${res.statusCode}');
    }
    final body = json.decode(res.body) as Map<String, dynamic>;
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) throw Exception(errors.values.first.toString());
    return body['response'] as List<dynamic>;
  }

  String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  MatchStatus _footballStatus(String s) => switch (s) {
        '1H' || '2H' || 'ET' || 'P' || 'LIVE' => MatchStatus.live,
        'HT' || 'BT' => MatchStatus.halftime,
        'FT' || 'AET' || 'PEN' => MatchStatus.finished,
        _ => MatchStatus.scheduled,
      };

  @override
  Future<List<FootballMatch>> football() async {
    final list = await _get('v3.football.api-sports.io', '/fixtures?date=${_date(DateTime.now())}');
    return list.take(60).map((f) {
      final st = f['fixture']['status'];
      return FootballMatch(
        id: '${f['fixture']['id']}',
        league: '${f['league']['name']} · ${f['league']['country']}',
        home: _team(f['teams']['home']['name'], logo: f['teams']['home']['logo']),
        away: _team(f['teams']['away']['name'], logo: f['teams']['away']['logo']),
        kickoff: DateTime.parse(f['fixture']['date']).toLocal(),
        status: _footballStatus(st['short'] ?? 'NS'),
        minute: st['elapsed'] ?? 0,
        apiHome: f['goals']['home'],
        apiAway: f['goals']['away'],
      );
    }).toList();
  }

  @override
  Future<void> loadMatchDetails(FootballMatch m) async {
    final events = await _get('v3.football.api-sports.io', '/fixtures/events?fixture=${m.id}');
    m.events = events.map((e) {
      final type = switch (e['type']) {
        'Goal' => EventType.goal,
        'Card' => (e['detail'] ?? '').toString().contains('Red') ? EventType.red : EventType.yellow,
        _ => EventType.sub,
      };
      final assist = e['assist']?['name'];
      return MatchEvent(
        e['time']['elapsed'] ?? 0,
        type,
        e['team']['name'] == m.home.name,
        e['player']?['name'] ?? '',
        assist == null ? null : (type == EventType.sub ? 'Sale $assist' : 'Asist. $assist'),
      );
    }).toList();

    final stats = await _get('v3.football.api-sports.io', '/fixtures/statistics?fixture=${m.id}');
    if (stats.length == 2) {
      int val(List s, String type) {
        final v = s.firstWhere((x) => x['type'] == type, orElse: () => {'value': 0})['value'];
        return int.tryParse('$v'.replaceAll('%', '')) ?? 0;
      }

      const map = {
        'Posesión (%)': 'Ball Possession',
        'Remates': 'Total Shots',
        'Remates al arco': 'Shots on Goal',
        'Córners': 'Corner Kicks',
        'Faltas': 'Fouls',
      };
      final h = stats[0]['statistics'] as List, a = stats[1]['statistics'] as List;
      m.stats = {for (final e in map.entries) e.key: [val(h, e.value), val(a, e.value)]};
    }
  }

  @override
  Future<List<BasketballGame>> basketball() async {
    final list = await _get('v2.nba.api-sports.io', '/games?date=${_date(DateTime.now())}');
    return list.map((g) {
      final short = g['status']['short'];
      List<int> lines(dynamic s) =>
          ((s['linescore'] ?? []) as List).map((x) => int.tryParse('$x') ?? 0).toList();
      final clock = '${g['status']['clock'] ?? '0:00'}'.split(':');
      return BasketballGame(
        id: '${g['id']}',
        home: _team(g['teams']['home']['name'], code: g['teams']['home']['code'], logo: g['teams']['home']['logo']),
        away: _team(g['teams']['visitors']['name'], code: g['teams']['visitors']['code'], logo: g['teams']['visitors']['logo']),
        tipoff: DateTime.parse(g['date']['start']).toLocal(),
        status: short == 2 ? MatchStatus.live : short == 3 ? MatchStatus.finished : MatchStatus.scheduled,
        quarter: g['periods']['current'] ?? 1,
        clock: clock.length == 2 ? (int.tryParse(clock[0]) ?? 0) * 60 + (int.tryParse(clock[1]) ?? 0) : 0,
        homeQ: lines(g['scores']['home']),
        awayQ: lines(g['scores']['visitors']),
      );
    }).toList();
  }

  @override
  Future<F1Data> formula1() async {
    final season = DateTime.now().year;
    final ranking = await _get('v1.formula-1.api-sports.io', '/rankings/drivers?season=$season');
    final races = await _get('v1.formula-1.api-sports.io', '/races?season=$season&type=Race');
    return F1Data(
      season,
      ranking.map((r) {
        final team = r['team']['name'] as String;
        return Driver(r['driver']['name'], team, _team(team).color,
            (r['points'] as num?)?.toInt() ?? 0, (r['wins'] as num?)?.toInt() ?? 0);
      }).toList(),
      races.map((r) => Race(
            r['competition']['name'],
            r['circuit']['name'],
            DateTime.parse(r['date']).toLocal(),
            r['status'] == 'Completed' ? const ['Finalizada'] : const [],
          )).toList(),
    );
  }
}
