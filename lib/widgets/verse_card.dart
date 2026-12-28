import '../services/verses.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class VerseCard extends StatefulWidget {
  const VerseCard({super.key});
  @override
  State<VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends State<VerseCard> {
  Verse? verse;
  @override
  void initState() {
    super.initState();
    Verses.home.next().then((result) {
      if (mounted && result != null) setState(() => verse = result);
    });
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [sky, Color(0xffe4f4ef)],
      ),
      border: Border.all(color: Colors.white54),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(74),
        topRight: Radius.circular(38),
        bottomRight: Radius.circular(82),
        bottomLeft: Radius.circular(38),
      ),
      boxShadow: softShadow,
    ),
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: const _Foliage(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 26),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 282,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    verse == null
                        ? '“O Senhor é meu\nPastor, e nada\nme faltará”'
                        : '“${verse!.text}”',
                    textAlign: TextAlign.center,
                    style: verseStyle.copyWith(
                      fontSize: (verse?.text.length ?? 0) > 90 ? 24 : 30,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    verse?.reference ?? 'Salmos 23:1',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 15,
                      letterSpacing: 0.65,
                      color: forest,
                      fontVariations: [FontVariation('wght', 650)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Foliage extends CustomPainter {
  const _Foliage();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width, size.height);
    _sprig(canvas, 1);
    canvas.restore();
    canvas.save();
    canvas.scale(-.72, -.72);
    _sprig(canvas, .68);
    canvas.restore();
  }

  void _sprig(Canvas canvas, double opacity) {
    final stem = Path()
      ..moveTo(-124, 14)
      ..quadraticBezierTo(-32, -34, -16, -152);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = forest.withValues(alpha: .24 * opacity),
    );
    final metric = stem.computeMetrics().first;
    for (final fraction in [.16, .32, .48, .63, .77, .9]) {
      final tangent = metric.getTangentForOffset(metric.length * fraction)!;
      for (final side in [-1, 1]) {
        canvas.save();
        canvas.translate(tangent.position.dx, tangent.position.dy);
        canvas.rotate(-tangent.angle + side * .85);
        final length = 65 - 32 * fraction;
        final path = Path()
          ..quadraticBezierTo(length * .4, -19, length, -6)
          ..quadraticBezierTo(length * .55, 12, 0, 0);
        canvas.drawPath(
          path,
          Paint()
            ..color = leaf.withValues(
              alpha: opacity * (side < 0 ? 0.29 : 0.42),
            ),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Foliage oldDelegate) => false;
}
