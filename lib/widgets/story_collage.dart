import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'square_photo.dart';
import 'story_palette.dart';

class StoryCollage extends StatelessWidget {
  const StoryCollage({
    super.key,
    required this.photos,
    required this.tone,
    required this.choose,
    this.date,
  });
  final List<ImageProvider?> photos;
  final StoryTone tone;
  final ValueChanged<int> choose;
  final String? date;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 9 / 16,
    child: LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        Widget tile(int i, double left, double top, double angle) {
          final image = photos[i];
          final fixed = i == 0 || i == 3;
          return Positioned(
            left: w * left,
            top: w * top,
            width: w * .435,
            child: Transform.rotate(
              angle: angle,
              child: Semantics(
                button: !fixed,
                label: fixed
                    ? 'Foto do card, posição ${i + 1}'
                    : image == null
                    ? 'Adicionar foto ${i + 1}'
                    : 'Trocar foto ${i + 1}',
                child: GestureDetector(
                  onTap: fixed ? null : () => choose(i),
                  behavior: HitTestBehavior.opaque,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xfffffaf0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: w * .028,
                          offset: Offset(0, w * .012),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        w * .012,
                        w * .012,
                        w * .012,
                        w * .037,
                      ),
                      child: AspectRatio(
                        aspectRatio: .79,
                        child: image == null
                            ? ColoredBox(
                                color: const Color(0xffeeeedf),
                                child: Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: w * .105,
                                  color: forest,
                                ),
                              )
                            : FramedPhoto.fromProvider(
                                image,
                                key: ValueKey(image),
                                radius: 0,
                                aspect: .79,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return ClipRect(
          child: ColoredBox(
            color: tone.mid,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photos.first != null)
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: w * .055,
                      sigmaY: w * .055,
                      tileMode: TileMode.clamp,
                    ),
                    child: Image(
                      image: photos.first!,
                      fit: BoxFit.cover,
                      opacity: const AlwaysStoppedAnimation(.38),
                    ),
                  ),
                DecoratedBox(decoration: BoxDecoration(gradient: tone.shade)),
                tile(1, .495, .245, .045),
                tile(2, .097, .782, .035),
                tile(0, .055, .154, -.065),
                tile(3, .515, .821, -.04),
                Positioned(
                  left: w * .09,
                  right: w * .09,
                  top: w * 1.445,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/images/logo-butterfly-go.png',
                        scale: 1,
                        width: w * .214,
                      ),
                      if (date != null)
                        Text(
                          date!,
                          textScaler: TextScaler.noScaling,
                          style: verseStyle.copyWith(
                            color: Colors.white,
                            fontSize: w * .049,
                            fontStyle: FontStyle.italic,
                            letterSpacing: .8,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
