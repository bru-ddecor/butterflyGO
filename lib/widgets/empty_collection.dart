import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const explanation =
    'É assim que chamamos no app os animais que você encontra pelo caminho: borboletas, mariposas, grilos, saguizinhos e outros visitantes da natureza.';

class EmptyCollection extends StatefulWidget {
  const EmptyCollection({super.key});
  @override
  State<EmptyCollection> createState() => _EmptyCollectionState();
}

class _EmptyCollectionState extends State<EmptyCollection> {
  final anchor = LayerLink();
  final bubble = OverlayPortalController();
  final group = Object();

  void close() {
    if (bubble.isShowing) setState(bubble.hide);
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: 'Nunito',
      fontVariations: [FontVariation("wght", 550)],
      fontSize: 17,
      height: 1.35,
      color: Colors.white,
      letterSpacing: 0,
    );
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: OverlayPortal(
          controller: bubble,
          overlayChildBuilder: (_) => Positioned(
            left: 0,
            top: 0,
            width: 340,
            child: CompositedTransformFollower(
              link: anchor,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topCenter,
              followerAnchor: Alignment.bottomCenter,
              offset: const Offset(0, -86),
              child: TapRegion(
                groupId: group,
                child: Material(
                  color: sky,
                  elevation: 1,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Semantics(
                      liveRegion: true,
                      child: const Text(
                        explanation,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontVariations: [FontVariation("wght", 550)],
                          height: 1.3,
                          color: forest,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: CompositedTransformTarget(
            link: anchor,
            child: SizedBox(
              width: 268,
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Nenhum '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: TapRegion(
                        groupId: group,
                        onTapOutside: (_) => close(),
                        child: Semantics(
                          expanded: bubble.isShowing,
                          hint: bubble.isShowing
                              ? 'Fechar explicação'
                              : 'Mostrar significado',
                          child: TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: EdgeInsets.zero,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => setState(bubble.toggle),
                            child: const Text(
                              'bichinho',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontVariations: [FontVariation("wght", 800)],
                                fontSize: 17,
                                height: 1.35,
                                letterSpacing: 0,
                                decoration: TextDecoration.underline,
                                decorationThickness: 2,
                                decorationColor: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const TextSpan(
                      text:
                          ' por aqui ainda. Tire sua primeira foto e comece sua coleção.',
                    ),
                  ],
                ),
                style: style,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
