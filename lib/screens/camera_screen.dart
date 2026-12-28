import 'package:flutter/material.dart';
import '../services/account.dart';
import '../services/capture.dart';
import '../services/collection.dart';
import '../theme/app_theme.dart';
import '../widgets/collection_sheet.dart';
import '../widgets/frame.dart';
import '../widgets/header.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    this.flowers,
    required this.profile,
    required this.collection,
    this.lens,
  });
  final Profile profile;
  final Collection collection;
  final Collection? flowers;
  final Lens? lens;
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  late final Capture camera;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    camera = Capture(widget.lens ?? DeviceLens())..activate(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (camera.phase == Phase.live) {
      camera.activate(state == AppLifecycleState.resumed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    camera.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final saved = await camera.save(widget.collection);
    if (mounted && saved) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: camera,
    builder: (context, _) {
      final live = camera.phase == Phase.live;
      final confirm = camera.phase == Phase.confirm;
      final review = camera.phase == Phase.review;
      return PopScope(
        canPop: !camera.saving,
        child: Frame(
          builder: (height) => Stack(
            children: [
              Column(
                children: [
                  ProfileHeader(profile: widget.profile),
                  SizedBox(
                    height: 68,
                    child: Row(
                      children: [
                        if (!live)
                          IconButton(
                            tooltip: 'Voltar',
                            onPressed: camera.saving ? null : camera.back,
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                        Expanded(
                          child: Text(
                            live
                                ? ''
                                : review
                                ? 'Escolha sua favorita'
                                : 'Escolha a categoria',
                            style: greetingStyle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: IconButton(
                            tooltip: 'Fechar',
                            onPressed: camera.saving
                                ? null
                                : () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 32,
                              color: forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 362,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0xffcfdac3),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: softShadow,
                      ),
                      child: live
                          ? _preview()
                          : Image.file(
                              camera.shots[camera.selected].file,
                              fit: BoxFit.contain,
                              cacheWidth: 1000,
                            ),
                    ),
                  ),
                  if (camera.error != null && (camera.ready || !live))
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(camera.error!, textAlign: TextAlign.center),
                    ),
                  if (confirm)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(
                        spacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final value in Category.values)
                            ChoiceChip(
                              label: Text(value.label),
                              selected: camera.category == value,
                              onSelected: camera.saving
                                  ? null
                                  : (_) => camera.choose(value),
                            ),
                        ],
                      ),
                    )
                  else if (camera.shots.isNotEmpty)
                    _Thumbnails(camera),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 65,
                    width: 362,
                    child: live
                        ? _Shutter(camera)
                        : FilledButton(
                            onPressed: review
                                ? camera.confirm
                                : camera.category != null && !camera.saving
                                ? save
                                : null,
                            child: Text(
                              review
                                  ? 'Usar esta foto'
                                  : camera.saving
                                  ? 'Salvando…'
                                  : 'Adicionar à coleção',
                              style: label,
                            ),
                          ),
                  ),
                  const SizedBox(height: 30),
                  if (live) const SizedBox(height: 65),
                ],
              ),
              if (live)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: CollectionSheet(
                    collection: widget.collection,
                    flowers: widget.flowers,
                    openHeight: height - 4,
                    closedHeight: 65,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _preview() {
    if (camera.ready) return camera.lens.preview();
    if (camera.error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(camera.error!, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => camera.activate(true),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter(this.camera);
  final Capture camera;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Fotografar',
    hint: 'Mantenha pressionado para a rajada',
    enabled: camera.ready,
    child: GestureDetector(
      onTap: camera.ready ? () => camera.take() : null,
      onLongPressStart: camera.ready ? (_) => camera.take(burst: true) : null,
      onLongPressEnd: (_) => camera.release(),
      onLongPressCancel: camera.release,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: camera.shooting ? leaf : forest,
          borderRadius: BorderRadius.circular(33),
          boxShadow: softShadow,
        ),
        child: Image.asset('assets/images/icone-camera.png', width: 65),
      ),
    ),
  );
}

class _Thumbnails extends StatelessWidget {
  const _Thumbnails(this.camera);
  final Capture camera;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 12),
      if (camera.phase == Phase.live)
        Text(
          camera.shooting
              ? '${camera.shots.length} fotos'
              : 'Toque em uma foto para escolher',
          style: const TextStyle(color: forest, fontWeight: FontWeight.bold),
        ),
      SizedBox(
        height: 72,
        child: Center(
          child: ListView.builder(
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: camera.shots.length,
            itemBuilder: (context, index) {
              final i = camera.shots.length - index - 1;
              return Semantics(
                button: true,
                label: 'Foto ${i + 1}',
                selected: i == camera.selected,
                child: GestureDetector(
                  onTap: camera.shooting ? null : () => camera.review(i),
                  child: Container(
                    width: 64,
                    margin: const EdgeInsets.all(4),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        width: 3,
                        color: i == camera.selected
                            ? Colors.white
                            : Colors.transparent,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        camera.shots[i].file,
                        cacheWidth: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ],
  );
}
