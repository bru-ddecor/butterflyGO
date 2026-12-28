import 'package:url_launcher/url_launcher.dart';
import '../services/verses.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class VerseCard extends StatefulWidget {
  const VerseCard({super.key, required this.provider});
  final VerseProvider provider;
  @override
  State<VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends State<VerseCard> with WidgetsBindingObserver {
  int generation = 0;
  bool paused = false;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      generation++;
      paused = true;
      setState(() {
        verse = null;
        loading = true;
      });
    } else if (state == AppLifecycleState.resumed && paused) {
      paused = false;
      load();
    }
  }

  Verse? verse;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  Future<void> load() async {
    final request = ++generation;
    final result = await widget.provider.next();
    if (mounted && request == generation) {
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

  Future<void> showNotice(Verse v) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text('Direitos autorais · ${v.translation}', style: greetingStyle),
      content: SingleChildScrollView(child: Text(v.copyright)),
      actions: [
        TextButton(
          onPressed: () => open(v.publisherUrl),
          child: Text('${v.publisher} ↗'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );

  Widget content(Verse v) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxHeight < 315 || v.text.length > 95;
      return Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                primary: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      v.text,
                      textAlign: TextAlign.center,
                      style: verseStyle.copyWith(
                        fontSize: v.text.length > 140
                            ? 19
                            : compact
                            ? 22
                            : 28,
                      ),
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
                  ],
                ),
              ),
            ),
          ),
          TextButtonTheme(
            data: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xff526450),
                textStyle: const TextStyle(fontFamily: 'DMSans', fontSize: 11),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: TextButton(
                    onPressed: () => showNotice(v),
                    child: Text(
                      v.publisher,
                      semanticsLabel: '${v.publisher}, direitos autorais',
                    ),
                  ),
                ),
                const Text('·'),
                Flexible(
                  child: TextButton(
                    onPressed: () => open(v.link),
                    child: Text('${v.platform} ↗'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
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
        padding: const EdgeInsets.fromLTRB(30, 20, 30, 0),
        child: verse != null
            ? content(verse!)
            : Center(
                child: loading
                    ? const Text('Carregando versículo…', style: greetingStyle)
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
