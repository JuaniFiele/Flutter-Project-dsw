import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/scores_provider.dart';
import 'basketball.dart';
import 'football.dart';
import 'formula1.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScoresProvider>();
    final liveFootball = p.football.where((m) => m.isLive).length;
    final liveBasket = p.basketball.where((g) => g.isLive).length;

    Widget body;
    if (p.loading && p.football.isEmpty) {
      body = const Center(child: CircularProgressIndicator(color: AppColors.accent));
    } else if (p.error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 42, color: AppColors.muted),
            const SizedBox(height: 12),
            Text('No se pudieron cargar los datos.\n${p.error}',
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            FilledButton(onPressed: p.load, child: const Text('Reintentar')),
          ]),
        ),
      );
    } else {
      body = IndexedStack(index: tab, children: const [FootballTab(), BasketballTab(), Formula1Tab()]);
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFF6D28D9)]),
              ),
              child: const Icon(Icons.bolt, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text('Sports Live', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21)),
          ]),
          const SizedBox(height: 4),
          Text(fechaLarga(DateTime.now()), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
        ]),
        actions: [
          if (p.liveCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.live.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  const LiveDot(),
                  const SizedBox(width: 6),
                  Text('${p.liveCount} en vivo',
                      style: const TextStyle(color: AppColors.live, fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          if (p.isDemo)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Tooltip(
                message: 'Datos de demostración',
                child: Text('DEMO',
                    style: TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w800, color: AppColors.muted)),
              ),
            ),
        ],
      ),
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: KeyedSubtree(key: ValueKey(tab), child: body)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(
            icon: Badge(isLabelVisible: liveFootball > 0, label: Text('$liveFootball'), backgroundColor: AppColors.live, child: const Icon(Icons.sports_soccer_outlined)),
            selectedIcon: const Icon(Icons.sports_soccer),
            label: 'Fútbol',
          ),
          NavigationDestination(
            icon: Badge(isLabelVisible: liveBasket > 0, label: Text('$liveBasket'), backgroundColor: AppColors.live, child: const Icon(Icons.sports_basketball_outlined)),
            selectedIcon: const Icon(Icons.sports_basketball),
            label: 'Básquet',
          ),
          const NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag), label: 'Fórmula 1'),
        ],
      ),
    );
  }
}
