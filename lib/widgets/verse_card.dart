import 'package:url_launcher/url_launcher.dart';
import '../services/verses.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class VerseCard extends StatefulWidget {
  const VerseCard({super.key, this.provider});
  final VerseProvider? provider;
  @override
  State<VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends State<VerseCard> {
  Verse? verse;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final result = await (widget.provider ?? NviProvider.home).next();
    if (mounted) {
      setState(() {
        verse = result;
        loading = false;
      });
    }
  }

  Future<void> open(Uri url) async {
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
    }
  }

  Widget content(Verse v) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        v.text,
        textAlign: TextAlign.center,
        style: verseStyle.copyWith(fontSize: v.text.length > 90 ? 24 : 30),
      ),
      const SizedBox(height: 14),
      Text(
        '${v.reference} · ${v.translation}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          color: forest,
          fontWeight: FontWeight.w600,
        ),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            onPressed: () => open(v.publisherUrl),
            child: Text(v.publisher),
          ),
          const Text('·'),
          TextButton(
            onPressed: () => open(v.link),
            child: Text('${v.platform} ↗'),
          ),
          IconButton(
            tooltip: 'Direitos autorais',
            icon: const Icon(Icons.info_outline, size: 18, color: forest),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialog) => AlertDialog(
                title: Text(v.edition),
                content: SingleChildScrollView(child: Text(v.copyright)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Fechar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  );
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
              child: verse != null
                  ? content(verse!)
                  : Center(
                      child: loading
                          ? const Text(
                              'Carregando versículo…',
                              style: greetingStyle,
                            )
                          : TextButton.icon(
                              onPressed: () {
                                setState(() => loading = true);
                                load();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Tentar carregar o versículo'),
                            ),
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
