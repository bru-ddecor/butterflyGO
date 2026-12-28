import '../widgets/story_palette.dart';
import '../widgets/story_collage.dart';
import '../widgets/collage_picker.dart';
import '../widgets/album_flower.dart';

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../services/collection.dart';
import '../theme/app_theme.dart';
import '../widgets/square_photo.dart';

const _channel = MethodChannel('butterfly/card');

class ShareCardButton extends StatefulWidget {
  const ShareCardButton(
    this.item, {
    super.key,
    required this.cards,
    required this.flowers,
  });
  final List<Sighting> cards, flowers;
  final Sighting item;
  @override
  State<ShareCardButton> createState() => _ShareCardButtonState();
}

class _ShareCardButtonState extends State<ShareCardButton> {
  Future<void> listen(bool active) async {
    try {
      await _channel.invokeMethod<void>('listen', active);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'screenshot' ||
          !mounted ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Quer uma versão com moldura?'),
          action: SnackBarAction(label: 'Criar', onPressed: open),
        ),
      );
    });
    listen(true);
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    listen(false);
    super.dispose();
  }

  void open() {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShareCard(
          widget.item,
          cards: widget.cards,
          flowers: widget.flowers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: open,
    icon: const Icon(Icons.auto_awesome_outlined),
    label: const Text(
      'Criar lembrança com moldura',
      textAlign: TextAlign.center,
    ),
  );
}

enum FrameStyle {
  polaroid('Polaroid', Color(0xfffffaf0)),
  forestGreen('Bosque', forest),
  mist('Orvalho', sky),
  field('Story · Jardim', Color(0xfffff8e9)),
  dusk('Story · Luar', forest),
  collage('Story · Colagem', forest);

  bool get story => this == field || tinted;
  bool get tinted => this == dusk || this == collage;

  const FrameStyle(this.label, this.color);
  final String label;
  final Color color;
}

class ShareCard extends StatefulWidget {
  const ShareCard(
    this.item, {
    super.key,
    required this.cards,
    required this.flowers,
  });
  final List<Sighting> cards, flowers;
  final Sighting item;
  @override
  State<ShareCard> createState() => _ShareCardState();
}

class _ShareCardState extends State<ShareCard> {
  final boundary = GlobalKey();
  StoryTone tone = StoryTone.mata;
  FrameStyle style = FrameStyle.polaroid;
  bool dated = false, busy = false;
  late final cardPhoto = FileImage(widget.item.image);
  final extras = List<ImageProvider?>.filled(2, null);
  bool get collage => style == FrameStyle.collage;
  bool get canExport => !busy && (!collage || !extras.contains(null));

  Future<void> choose(int index) async {
    if (busy || (index != 1 && index != 2)) return;
    setState(() => busy = true);
    try {
      final selected = await pickCollagePhoto(
        context,
        widget.cards,
        widget.flowers,
      );
      if (!mounted || selected == null) return;
      var failed = false;
      await precacheImage(selected, context, onError: (_, __) => failed = true);
      if (!mounted) return;
      if (failed) throw const FormatException();
      setState(() => extras[index - 1] = selected);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível abrir a foto. Escolha outra.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  late final ready = load();
  Future<bool> load() async {
    var failed = false;
    for (final provider in <ImageProvider>[
      FileImage(widget.item.image),
      const ExactAssetImage('assets/images/logo-butterfly-go.png'),
    ]) {
      if (!mounted) return false;
      await precacheImage(provider, context, onError: (_, __) => failed = true);
    }
    return !failed;
  }

  Future<void> export(bool save) async {
    if (!canExport) return;
    setState(() => busy = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final box =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final origin = box.localToGlobal(Offset.zero) & box.size;
      final image = await box.toImage(pixelRatio: 1080 / box.size.width);
      final ByteData? bytes;
      try {
        bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
      if (!mounted) return;
      final png = bytes!.buffer.asUint8List();
      if (save) {
        final saved = await _channel.invokeMethod<bool>('save', png);
        if (mounted && saved == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Imagem salva na galeria.')),
          );
        }
      } else {
        await Share.shareXFiles(
          [XFile.fromData(png, mimeType: 'image/png')],
          fileNameOverrides: ['Butterfly-GO.png'],
          sharePositionOrigin: origin,
        );
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'permission'
                  ? 'Permita salvar fotos nas configurações do celular.'
                  : 'Não foi possível exportar a imagem.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível exportar a imagem.')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xffe8eddc),
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: forest,
      title: const Text('Criar lembrança', style: greetingStyle),
    ),
    body: SafeArea(
      child: FutureBuilder<bool>(
        future: ready,
        builder: (context, snapshot) {
          if (snapshot.data != true) {
            return Center(
              child: Text(
                snapshot.connectionState == ConnectionState.done
                    ? 'Não foi possível abrir a foto.'
                    : 'Preparando foto…',
              ),
            );
          }
          return AbsorbPointer(
            absorbing: busy,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: style.story
                            ? (MediaQuery.sizeOf(context).height < 720
                                  ? 216
                                  : 270)
                            : 420,
                      ),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x28435036),
                              blurRadius: 18,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        child: RepaintBoundary(
                          key: boundary,
                          child: collage
                              ? StoryCollage(
                                  photos: [cardPhoto, ...extras, cardPhoto],
                                  tone: tone,
                                  choose: choose,
                                  date: dated
                                      ? MemoryPrint.formatDate(widget.item.date)
                                      : null,
                                )
                              : MemoryPrint(
                                  widget.item,
                                  style,
                                  dated,
                                  tone: tone,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    collage
                        ? 'A foto do card se repete na diagonal. Toque nos outros dois espaços para escolher ou trocar as fotos.'
                        : 'Arraste a foto para enquadrar',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      for (final option in FrameStyle.values)
                        ChoiceChip(
                          showCheckmark: false,
                          label: Text(option.label),
                          selected: option == style,
                          onSelected: (_) => setState(() => style = option),
                        ),
                    ],
                  ),
                  if (style.tinted)
                    StoryPalette(
                      tone,
                      (selected) => setState(() => tone = selected),
                    ),
                  SwitchListTile(
                    title: Text(
                      collage
                          ? 'Mostrar data do card original'
                          : 'Mostrar data da foto',
                    ),
                    value: dated,
                    onChanged: (value) => setState(() => dated = value),
                  ),
                  FilledButton.icon(
                    onPressed: !canExport ? null : () => export(true),
                    icon: const Icon(Icons.save_alt_rounded),
                    label: const Text('Salvar na galeria'),
                  ),
                  TextButton.icon(
                    onPressed: !canExport ? null : () => export(false),
                    icon: const Icon(Icons.ios_share),
                    label: const Text('Compartilhar'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class MemoryPrint extends StatelessWidget {
  const MemoryPrint(
    this.item,
    this.style,
    this.dated, {
    this.tone = StoryTone.mata,
    super.key,
  });
  final StoryTone tone;
  final Sighting item;
  final FrameStyle style;
  final bool dated;
  String get date => formatDate(item.date);
  static String formatDate(DateTime captured) {
    final d = captured.toLocal();
    const months = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    return '${d.day.toString().padLeft(2, '0')} · ${months[d.month - 1]} · ${d.year}';
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      if (style.story) return _Story(item, style, dated ? date : null, w, tone);
      final ink = style == FrameStyle.forestGreen ? Colors.white : forest;
      return ColoredBox(
        color: style.color,
        child: Padding(
          padding: EdgeInsets.fromLTRB(w * .05, w * .05, w * .05, 0),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: switch (style) {
                  FrameStyle.collage ||
                  FrameStyle.field ||
                  FrameStyle.dusk ||
                  FrameStyle.polaroid => BorderRadius.zero,
                  FrameStyle.forestGreen => BorderRadius.vertical(
                    top: Radius.circular(w * .45),
                  ),
                  FrameStyle.mist => BorderRadius.only(
                    topLeft: Radius.circular(w * .22),
                    bottomRight: Radius.circular(w * .22),
                  ),
                },
                child: SquarePhoto(item.image, radius: 0),
              ),
              SizedBox(
                height: w * .21,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.editableTitle.isNotEmpty)
                            Text(
                              item.editableTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: TextScaler.noScaling,
                              style: verseStyle.copyWith(
                                fontSize: w * .061,
                                color: ink,
                              ),
                            ),
                          if (dated)
                            Text(
                              date,
                              textScaler: TextScaler.noScaling,
                              style: verseStyle.copyWith(
                                fontSize: w * .042,
                                color: ink,
                                fontStyle: FontStyle.italic,
                                letterSpacing: 1.1,
                                fontVariations: const [
                                  FontVariation('wght', 350),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Image.asset(
                      scale: 1,
                      'assets/images/logo-butterfly-go.png',
                      width: w * .24,
                      color: ink.withValues(alpha: .76),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Story extends StatelessWidget {
  const _Story(this.item, this.style, this.date, this.w, this.tone);
  final StoryTone tone;
  final Sighting item;
  final FrameStyle style;
  final String? date;
  final double w;
  @override
  Widget build(BuildContext context) {
    final garden = style == FrameStyle.field;
    final ink = garden ? forest : Colors.white;
    return AspectRatio(
      aspectRatio: 9 / 16,
      child: ColoredBox(
        color: style.color,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (garden) ...[
              Positioned(
                top: w * .205,
                left: w * .07,
                right: w * .07,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(w * .43),
                    bottom: Radius.circular(w * .025),
                  ),
                  child: FramedPhoto(item.image, radius: 0, aspect: .86),
                ),
              ),
              Positioned(
                top: w * 1.141,
                left: w * .435,
                child: Container(
                  width: w * .13,
                  height: w * .13,
                  padding: EdgeInsets.all(w * .02),
                  decoration: BoxDecoration(
                    color: style.color,
                    shape: BoxShape.circle,
                  ),
                  child: const AlbumFlower(size: 100),
                ),
              ),
            ] else ...[
              FramedPhoto(item.image, radius: 0, aspect: 9 / 16),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: tone.shade),
                ),
              ),
            ],
            Positioned(
              left: w * .075,
              right: w * .075,
              bottom: w * .265,
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: garden
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (item.editableTitle.isNotEmpty)
                      Text(
                        item.editableTitle,
                        textScaler: TextScaler.noScaling,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: verseStyle.copyWith(
                          fontSize: w * (garden ? .068 : .09),
                          color: ink,
                        ),
                      ),
                    if (date != null)
                      Text(
                        date!,
                        textScaler: TextScaler.noScaling,
                        style: verseStyle.copyWith(
                          fontSize: w * .042,
                          color: ink,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 1,
                        ),
                      ),
                    SizedBox(height: w * .027),
                    Image.asset(
                      'assets/images/logo-butterfly-go.png',
                      scale: 1,
                      width: w * .19,
                      color: ink.withValues(alpha: .85),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
