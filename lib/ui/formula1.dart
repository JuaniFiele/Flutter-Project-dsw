import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state/scores_provider.dart';
import 'theme.dart';
import 'widgets.dart';

class Formula1Tab extends StatelessWidget {
  const Formula1Tab({super.key});

  @override
  Widget build(BuildContext context) {
    final f1 = context.watch<ScoresProvider>().f1;
    if (f1 == null) return const EmptyState(Icons.flag, 'Sin datos de Fórmula 1.');
    final next = f1.races.where((r) => !r.done).toList()..sort((a, b) => a.date.compareTo(b.date));
    final done = f1.races.where((r) => r.done).toList()..sort((a, b) => b.date.compareTo(a.date));
    final maxPts = f1.drivers.isEmpty ? 1 : f1.drivers.first.points;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (next.isNotEmpty) ...[
          const SectionTitle('Próxima carrera'),
          _NextRace(next.first),
        ],
        SectionTitle('Campeonato de pilotos ${f1.season}'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(children: [
            for (var i = 0; i < f1.drivers.length; i++)
              _DriverRow(i + 1, f1.drivers[i], maxPts, last: i == f1.drivers.length - 1),
          ]),
        ),
        if (done.isNotEmpty) ...[
          const SectionTitle('Últimos resultados'),
          for (final r in done) ...[_RaceResult(r), const SizedBox(height: 8)],
        ],
      ],
    );
  }
}

class _NextRace extends StatelessWidget {
  final Race r;
  const _NextRace(this.r);

  @override
  Widget build(BuildContext context) {
    final days = r.date.difference(DateTime.now()).inDays;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        gradient: const LinearGradient(colors: [Color(0xFF2A1E4A), AppColors.card]),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${r.circuit} · ${fechaCorta(r.date)}', style: const TextStyle(color: AppColors.muted)),
          ]),
        ),
        Column(children: [
          Text('${days < 0 ? 0 : days}',
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.accent)),
          const Text('días', style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ]),
      ]),
    );
  }
}

class _DriverRow extends StatelessWidget {
  final int pos;
  final Driver d;
  final int maxPts;
  final bool last;
  const _DriverRow(this.pos, this.d, this.maxPts, {this.last = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.line))),
        child: Row(children: [
          SizedBox(
            width: 26,
            child: Text('$pos',
                style: TextStyle(fontWeight: FontWeight.w800, color: pos <= 3 ? AppColors.accent : AppColors.muted)),
          ),
          Container(width: 4, height: 34, decoration: BoxDecoration(color: d.color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('${d.team}${d.wins > 0 ? ' · ${d.wins} ${d.wins == 1 ? 'victoria' : 'victorias'}' : ''}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: maxPts == 0 ? 0 : d.points / maxPts),
                duration: Duration(milliseconds: 700 + pos * 90),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(value: v, minHeight: 3, backgroundColor: AppColors.line, color: d.color),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 14),
          Text('${d.points}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const Text(' pts', style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ]),
      );
}

class _RaceResult extends StatelessWidget {
  final Race r;
  const _RaceResult(this.r);

  @override
  Widget build(BuildContext context) {
    const medals = [Color(0xFFFACC15), Color(0xFFCBD5E1), Color(0xFFD97706)];
    return AppCard(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('${r.circuit} · ${fechaCorta(r.date)}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
        ),
        if (r.podium.length >= 3)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: medals[i], shape: BoxShape.circle)),
                  const SizedBox(width: 7),
                  Text(r.podium[i], style: TextStyle(fontSize: 12.5, fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w400)),
                ]),
              ),
          ])
        else
          const Text('Finalizada', style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
      ]),
    );
  }
}
