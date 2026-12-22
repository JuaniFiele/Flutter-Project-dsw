import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state/scores_provider.dart';
import 'theme.dart';
import 'widgets.dart';

String footballStatus(FootballMatch m) => switch (m.status) {
      MatchStatus.live => "${m.minute}'",
      MatchStatus.halftime => 'ET',
      MatchStatus.finished => 'Final',
      MatchStatus.scheduled => hora(m.kickoff),
    };

bool _recent(DateTime? t) => t != null && DateTime.now().difference(t).inMilliseconds < 3000;

class FootballTab extends StatefulWidget {
  const FootballTab({super.key});
  @override
  State<FootballTab> createState() => _FootballTabState();
}

class _FootballTabState extends State<FootballTab> {
  bool onlyLive = false;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScoresProvider>();
    final all = p.football;
    final matches = onlyLive ? all.where((m) => m.isLive).toList() : all;
    final liveN = all.where((m) => m.isLive).length;

    final leagues = <String, List<FootballMatch>>{};
    for (final m in matches) {
      leagues.putIfAbsent(m.league, () => []).add(m);
    }
    // Primero las ligas con partidos en vivo.
    final ordered = leagues.entries.toList()
      ..sort((a, b) => (b.value.any((m) => m.isLive) ? 1 : 0) - (a.value.any((m) => m.isLive) ? 1 : 0));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(children: [
          _Filter('Todos', !onlyLive, () => setState(() => onlyLive = false)),
          const SizedBox(width: 8),
          _Filter('En vivo · $liveN', onlyLive, () => setState(() => onlyLive = true), live: true),
        ]),
        if (matches.isEmpty) const EmptyState(Icons.sports_soccer, 'No hay partidos para mostrar.'),
        for (final e in ordered) ...[
          SectionTitle(e.key),
          for (final m in e.value) ...[
            MatchRow(m),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _Filter extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool live;
  const _Filter(this.label, this.selected, this.onTap, {this.live = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent.withValues(alpha: .16) : AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.accent : AppColors.line),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (live) ...[const LiveDot(), const SizedBox(width: 7)],
            Text(label,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: selected ? AppColors.text : AppColors.muted)),
          ]),
        ),
      );
}

class MatchRow extends StatelessWidget {
  final FootballMatch m;
  const MatchRow(this.m, {super.key});

  @override
  Widget build(BuildContext context) {
    final goal = _recent(m.lastGoalAt);
    final showScore = m.status != MatchStatus.scheduled;
    final hw = m.status == MatchStatus.finished && m.homeGoals > m.awayGoals;
    final aw = m.status == MatchStatus.finished && m.awayGoals > m.homeGoals;
    final fin = m.status == MatchStatus.finished;

    Widget line(Team t, int goals, bool winner) => Row(children: [
          TeamBadge(t, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Text(t.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: winner || !fin ? FontWeight.w600 : FontWeight.w400,
                  color: fin && !winner ? AppColors.muted : AppColors.text,
                )),
          ),
          if (showScore)
            AnimatedScore(goals,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: fin && !winner ? AppColors.muted : AppColors.text,
                )),
        ]);

    return AppCard(
      highlight: goal ? AppColors.accent : null,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailScreen(m))),
      child: Row(children: [
        SizedBox(
          width: 52,
          child: Center(child: StatusPill(footballStatus(m), live: m.isLive)),
        ),
        Container(width: 1, height: 52, color: AppColors.line, margin: const EdgeInsets.only(right: 12)),
        Expanded(
          child: Column(children: [
            line(m.home, m.homeGoals, hw),
            const SizedBox(height: 8),
            line(m.away, m.awayGoals, aw),
          ]),
        ),
        if (goal)
          const Padding(
            padding: EdgeInsets.only(left: 10),
            child: Text('¡GOL!', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900, fontSize: 12)),
          ),
      ]),
    );
  }
}

// ───────────── Detalle del partido ─────────────

class MatchDetailScreen extends StatefulWidget {
  final FootballMatch m;
  const MatchDetailScreen(this.m, {super.key});
  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  @override
  void initState() {
    super.initState();
    final p = context.read<ScoresProvider>();
    if (!p.isDemo) p.loadDetails(widget.m);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<ScoresProvider>();
    final m = widget.m;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: Text(m.league.split(' · ').first, style: const TextStyle(fontSize: 17))),
        body: Column(children: [
          _Scoreboard(m),
          const TabBar(tabs: [Tab(text: 'Resumen'), Tab(text: 'Estadísticas')]),
          Expanded(
            child: TabBarView(children: [_Timeline(m), _Stats(m)]),
          ),
        ]),
      ),
    );
  }
}

class _Scoreboard extends StatelessWidget {
  final FootballMatch m;
  const _Scoreboard(this.m);

  @override
  Widget build(BuildContext context) {
    final scorers = (bool home) => m.visibleEvents
        .where((e) => e.type == EventType.goal && e.home == home)
        .map((e) => "${e.player} ${e.minute}'")
        .join('\n');

    Widget side(Team t, bool home) => Expanded(
          child: Column(children: [
            TeamBadge(t, size: 58),
            const SizedBox(height: 10),
            Text(t.name,
                textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            const SizedBox(height: 6),
            Text(scorers(home),
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 11.5, height: 1.45)),
          ]),
        );

    const big = TextStyle(fontSize: 40, fontWeight: FontWeight.w800, height: 1);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [m.home.color.withValues(alpha: .22), AppColors.card, m.away.color.withValues(alpha: .22)],
        ),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        side(m.home, true),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(children: [
            if (m.status == MatchStatus.scheduled)
              Text(hora(m.kickoff), style: big.copyWith(fontSize: 30))
            else
              Row(children: [
                AnimatedScore(m.homeGoals, style: big),
                const Text('  –  ', style: TextStyle(fontSize: 26, color: AppColors.muted)),
                AnimatedScore(m.awayGoals, style: big),
              ]),
            const SizedBox(height: 12),
            StatusPill(
              m.status == MatchStatus.halftime
                  ? 'Entretiempo'
                  : m.status == MatchStatus.scheduled
                      ? fechaCorta(m.kickoff)
                      : footballStatus(m),
              live: m.isLive,
            ),
          ]),
        ),
        side(m.away, false),
      ]),
    );
  }
}

class _Timeline extends StatelessWidget {
  final FootballMatch m;
  const _Timeline(this.m);

  @override
  Widget build(BuildContext context) {
    final ev = m.visibleEvents.reversed.toList();
    if (ev.isEmpty) {
      return EmptyState(Icons.schedule,
          m.status == MatchStatus.scheduled ? 'El partido todavía no empezó.' : 'Todavía no hubo incidencias.');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: ev.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _EventTile(ev[i], key: ValueKey('${ev[i].minute}${ev[i].player}')),
    );
  }
}

class _EventTile extends StatelessWidget {
  final MatchEvent e;
  const _EventTile(this.e, {super.key});

  Widget _icon() => switch (e.type) {
        EventType.goal => const Icon(Icons.sports_soccer, size: 18, color: AppColors.text),
        EventType.yellow => Container(width: 11, height: 15, decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(2))),
        EventType.red => Container(width: 11, height: 15, decoration: BoxDecoration(color: AppColors.live, borderRadius: BorderRadius.circular(2))),
        EventType.sub => const Icon(Icons.swap_vert, size: 18, color: AppColors.win),
      };

  @override
  Widget build(BuildContext context) {
    final label = switch (e.type) {
      EventType.goal => 'Gol',
      EventType.yellow => 'Amarilla',
      EventType.red => 'Roja',
      EventType.sub => 'Cambio',
    };
    final content = Column(
      crossAxisAlignment: e.home ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(e.player, style: TextStyle(fontWeight: FontWeight.w700, fontSize: e.type == EventType.goal ? 15 : 14)),
        Text(e.detail ?? label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child)),
      child: AppCard(
        highlight: e.type == EventType.goal ? AppColors.accent.withValues(alpha: .6) : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          Expanded(child: e.home ? content : const SizedBox()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(children: [
              _icon(),
              const SizedBox(height: 4),
              Text("${e.minute}'", style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w700)),
            ]),
          ),
          Expanded(child: e.home ? const SizedBox() : content),
        ]),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  final FootballMatch m;
  const _Stats(this.m);

  @override
  Widget build(BuildContext context) {
    if (m.status == MatchStatus.scheduled || m.stats.isEmpty) {
      return const EmptyState(Icons.bar_chart, 'Las estadísticas aparecen cuando empieza el partido.');
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        for (final name in m.stats.keys) ...[
          _StatBar(name, m.statAt(name), m.home.color, m.away.color),
          const SizedBox(height: 18),
        ],
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  final String name;
  final List<int> v;
  final Color hc, ac;
  const _StatBar(this.name, this.v, this.hc, this.ac);

  @override
  Widget build(BuildContext context) {
    final total = (v[0] + v[1]) == 0 ? 1 : v[0] + v[1];
    // Colores fijos: los de los clubes pueden ser parecidos (dos rojos, dos blancos).
    Color light(Color c) => c == hc ? AppColors.accent : const Color(0xFFB8BCC8);
    return Column(children: [
      Row(children: [
        Text('${v[0]}', style: const TextStyle(fontWeight: FontWeight.w700)),
        Expanded(child: Text(name, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
        Text('${v[1]}', style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 7),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 7,
          child: Row(children: [
            Expanded(
              flex: (v[0] * 1000 ~/ total).clamp(1, 1000),
              child: AnimatedContainer(duration: const Duration(milliseconds: 400), color: light(hc)),
            ),
            const SizedBox(width: 3),
            Expanded(
              flex: (v[1] * 1000 ~/ total).clamp(1, 1000),
              child: AnimatedContainer(duration: const Duration(milliseconds: 400), color: light(ac)),
            ),
          ]),
        ),
      ),
    ]);
  }
}
