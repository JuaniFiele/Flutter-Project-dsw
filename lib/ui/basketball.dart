import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state/scores_provider.dart';
import 'theme.dart';
import 'widgets.dart';

String quarterName(int q) => q <= 4 ? '${q}º C' : 'Supl.';

String basketStatus(BasketballGame g) => switch (g.status) {
      MatchStatus.live || MatchStatus.halftime => '${quarterName(g.quarter)} · ${g.clockText}',
      MatchStatus.finished => 'Final',
      MatchStatus.scheduled => hora(g.tipoff),
    };

class BasketballTab extends StatelessWidget {
  const BasketballTab({super.key});

  @override
  Widget build(BuildContext context) {
    final games = context.watch<ScoresProvider>().basketball;
    final live = games.where((g) => g.isLive).toList();
    final rest = games.where((g) => !g.isLive).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (games.isEmpty) const EmptyState(Icons.sports_basketball, 'No hay partidos de la NBA hoy.'),
        if (live.isNotEmpty) const SectionTitle('En vivo · NBA'),
        for (final g in live) ...[GameCard(g), const SizedBox(height: 10)],
        if (rest.isNotEmpty) const SectionTitle('Hoy · NBA'),
        for (final g in rest) ...[GameCard(g), const SizedBox(height: 10)],
      ],
    );
  }
}

class GameCard extends StatelessWidget {
  final BasketballGame g;
  const GameCard(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final scored = g.lastScoreAt != null && DateTime.now().difference(g.lastScoreAt!).inMilliseconds < 1400;
    final fin = g.status == MatchStatus.finished;
    final started = g.status != MatchStatus.scheduled;

    Widget side(Team t, int pts, bool home) {
      final winner = fin && (home ? g.homePts > g.awayPts : g.awayPts > g.homePts);
      final flash = scored && g.lastScoreHome == home;
      return Expanded(
        child: Column(children: [
          TeamBadge(t, size: 46),
          const SizedBox(height: 8),
          Text(t.name.split(' ').last,
              style: TextStyle(fontWeight: FontWeight.w700, color: fin && !winner ? AppColors.muted : AppColors.text)),
          const SizedBox(height: 2),
          Text(home ? 'Local' : 'Visitante', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          const SizedBox(height: 8),
          if (started)
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: flash ? AppColors.accent : (fin && !winner ? AppColors.muted : AppColors.text),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              child: Text('$pts'),
            ),
        ]),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailScreen(g))),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          side(g.away, g.awayPts, false),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Column(children: [
              StatusPill(basketStatus(g), live: g.isLive),
              if (g.isLive) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: 70,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ((g.quarter - 1) * 720 + (720 - g.clock)) / 2880,
                      minHeight: 4,
                      backgroundColor: AppColors.line,
                      color: AppColors.live,
                    ),
                  ),
                ),
              ],
            ]),
          ),
          side(g.home, g.homePts, true),
        ]),
      ]),
    );
  }
}

class GameDetailScreen extends StatelessWidget {
  final BasketballGame g;
  const GameDetailScreen(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<ScoresProvider>();
    final cells = (List<int> q) => [for (var i = 0; i < 4; i++) i < q.length ? '${q[i]}' : '–'];
    TableRow row(Team t, List<int> q, int total) => TableRow(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [TeamBadge(t, size: 24), const SizedBox(width: 8), Text(t.short, style: const TextStyle(fontWeight: FontWeight.w700))]),
          ),
          for (final c in cells(q)) Center(child: Text(c)),
          Center(child: Text('$total', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        ]);
    const head = TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600);

    final diff = g.homePts - g.awayPts;
    final leader = diff == 0 ? null : (diff > 0 ? g.home : g.away);

    return Scaffold(
      appBar: AppBar(title: const Text('NBA', style: TextStyle(fontSize: 17))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GameCard(g),
        const SectionTitle('Puntos por cuarto'),
        AppCard(
          child: Table(
            columnWidths: const {0: FlexColumnWidth(2.2)},
            children: [
              const TableRow(children: [
                Text('Equipo', style: head),
                Center(child: Text('1º', style: head)),
                Center(child: Text('2º', style: head)),
                Center(child: Text('3º', style: head)),
                Center(child: Text('4º', style: head)),
                Center(child: Text('Total', style: head)),
              ]),
              row(g.away, g.awayQ, g.awayPts),
              row(g.home, g.homeQ, g.homePts),
            ],
          ),
        ),
        if (g.status != MatchStatus.scheduled) ...[
          const SectionTitle('Diferencia'),
          AppCard(
            child: Row(children: [
              Icon(leader == null ? Icons.drag_handle : Icons.trending_up, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  leader == null
                      ? 'Partido empatado'
                      : '${leader.name} ${g.status == MatchStatus.finished ? 'ganó' : 'gana'} por ${diff.abs()}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}
