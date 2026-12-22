import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repository.dart';
import 'state/scores_provider.dart';
import 'ui/home.dart';
import 'ui/theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ScoresProvider(SportsRepository.create())..load(),
      child: const SportsLiveApp(),
    ),
  );
}

class SportsLiveApp extends StatelessWidget {
  const SportsLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sports Live',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // En pantallas anchas (web) la app se muestra con ancho de celular.
      builder: (context, child) {
        // ?video=1: dibuja la app al doble de tamaño (para grabar demos nítidas).
        if (Uri.base.queryParameters['video'] == '1') {
          final size = MediaQuery.sizeOf(context) / 2;
          return Transform.scale(
            scale: 2,
            alignment: Alignment.topLeft,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: size.width,
              maxWidth: size.width,
              minHeight: size.height,
              maxHeight: size.height,
              child: MediaQuery(data: MediaQuery.of(context).copyWith(size: size), child: child!),
            ),
          );
        }
        return ColoredBox(
          color: const Color(0xFF07080B),
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child),
          ),
        );
      },
      home: const HomeScreen(),
    );
  }
}
