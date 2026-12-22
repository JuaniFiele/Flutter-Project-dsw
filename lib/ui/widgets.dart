import 'package:flutter/material.dart';
import '../models.dart';
import 'theme.dart';

/// Escudo del equipo: el real si lo informa la API; si no, uno genérico
/// dibujado con los colores del club.
class TeamBadge extends StatelessWidget {
  final Team team;
  final double size;
  const TeamBadge(this.team, {super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final generic = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CrestPainter(team, showText: size >= 44)),
    );
    if (team.logoUrl == null) return generic;
    return SizedBox(
      width: size,
      height: size,
      child: Image.network(
        team.logoUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => generic,
        loadingBuilder: (_, child, progress) => progress == null ? child : generic,
      ),
    );
  }
}

class _CrestPainter extends CustomPainter {
  final Team t;
  final bool showText;
  _CrestPainter(this.t, {required this.showText});

  Path _shield(Size s) {
    final w = s.width, h = s.height;
    final x0 = w * .1, x1 = w * .9, top = h * .04;
    return Path()
      ..moveTo(x0, top + h * .06)
      ..quadraticBezierTo(w * .5, top - h * .02, x1, top + h * .06)
      ..lineTo(x1, h * .5)
      ..cubicTo(x1, h * .74, w * .68, h * .88, w * .5, h * .97)
      ..cubicTo(w * .32, h * .88, x0, h * .74, x0, h * .5)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final round = t.crest == Crest.round;
    final shape = round
        ? (Path()..addOval(Rect.fromCircle(center: Offset(w / 2, h / 2), radius: w * .46)))
        : _shield(s);
    final p = Paint()..isAntiAlias = true;

    // Sombra suave.
    canvas.drawPath(shape.shift(Offset(0, h * .03)), Paint()..color = Colors.black.withValues(alpha: .35));

    canvas.save();
    canvas.clipPath(shape);
    p.color = t.color;
    canvas.drawRect(Offset.zero & s, p);
    p.color = t.color2;
    switch (t.crest) {
      case Crest.stripes:
        final n = 5, sw = w / n;
        for (var i = 1; i < n; i += 2) {
          canvas.drawRect(Rect.fromLTWH(i * sw, 0, sw, h), p);
        }
      case Crest.halves:
        canvas.drawRect(Rect.fromLTWH(w / 2, 0, w / 2, h), p);
      case Crest.band:
        canvas.drawRect(Rect.fromLTWH(0, h * .36, w, h * .2), p);
      case Crest.sash:
        canvas.drawPath(
            Path()
              ..moveTo(0, h * .18)
              ..lineTo(w * .3, 0)
              ..lineTo(w, h * .75)
              ..lineTo(w * .72, h)
              ..close(),
            p);
      case Crest.round:
        canvas.drawCircle(Offset(w / 2, h / 2), w * .3, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .07
          ..color = t.color2);
      case Crest.solid:
        break;
    }
    // Brillo superior para dar volumen.
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: .22), Colors.transparent, Colors.black.withValues(alpha: .18)],
        ).createShader(Offset.zero & s),
    );
    canvas.restore();

    // Borde.
    final border = t.crest == Crest.solid || t.crest == Crest.round ? t.color2 : Colors.white;
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * (round ? .05 : .06)
        ..color = Color.lerp(border, Colors.white, .15)!.withValues(alpha: .9),
    );

    if (showText) {
      final text = t.short.length > 3 ? t.short.substring(0, 3) : t.short;
      final style = TextStyle(fontSize: w * .24, fontWeight: FontWeight.w900, letterSpacing: .5);
      TextPainter tp(Paint fg) =>
          TextPainter(text: TextSpan(text: text, style: style.copyWith(foreground: fg)), textDirection: TextDirection.ltr)
            ..layout();
      final outline = tp(Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .05
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.black.withValues(alpha: .75));
      final fill = tp(Paint()..color = Colors.white);
      final o = Offset((w - fill.width) / 2, (round ? h * .5 : h * .47) - fill.height / 2);
      outline.paint(canvas, o);
      fill.paint(canvas, o);
    }
  }

  @override
  bool shouldRepaint(_CrestPainter old) => old.t != t || old.showText != showText;
}

/// Punto rojo que late, para lo que está en vivo.
class LiveDot extends StatefulWidget {
  final double size;
  const LiveDot({super.key, this.size = 7});
  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: .35, end: 1.0).animate(_c),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: const BoxDecoration(color: AppColors.live, shape: BoxShape.circle),
        ),
      );
}

/// Número que hace un pequeño "pop" cuando cambia.
class AnimatedScore extends StatelessWidget {
  final int value;
  final TextStyle style;
  const AnimatedScore(this.value, {super.key, required this.style});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, a) => ScaleTransition(
          scale: Tween(begin: 1.6, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          child: FadeTransition(opacity: a, child: child),
        ),
        child: Text('$value', key: ValueKey(value), style: style),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Row(children: [
          Expanded(
            child: Text(text.toUpperCase(),
                style: const TextStyle(
                    fontSize: 11.5, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: AppColors.muted)),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? highlight;
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap, this.highlight});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          color: highlight != null ? Color.lerp(AppColors.card, highlight, .14) : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: highlight ?? AppColors.line),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

/// Etiqueta de estado: "EN VIVO 58'", "ET", "Final" o la hora.
class StatusPill extends StatelessWidget {
  final String text;
  final bool live;
  const StatusPill(this.text, {super.key, this.live = false});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (live) ...[const LiveDot(), const SizedBox(width: 6)],
        Text(text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: live ? AppColors.live : AppColors.muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
      ]);
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(children: [
          Icon(icon, size: 40, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        ]),
      );
}
