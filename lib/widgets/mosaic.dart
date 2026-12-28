import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../screens/flower_view.dart';
import '../theme/app_theme.dart';

typedef PhotoRow = ({int start, int end, double height});

List<PhotoRow> arrange(List<double> ratios, double width) {
  final rows = <PhotoRow>[];
  var start = 0;
  double sum = 0;
  for (var i = 0; i < ratios.length; i++) {
    sum += ratios[i];
    // Uma soma de 1,5 preenche a largura com altura máxima de 2/3.
    if (sum >= 1.5 || i == ratios.length - 1) {
      rows.add((start: start, end: i + 1, height: width / math.max(sum, 1.5)));
      start = i + 1;
      sum = 0;
    }
  }
  return rows;
}

class Mosaic extends StatelessWidget {
  const Mosaic({super.key, required this.photos, required this.album});
  final List<Sighting> photos;
  final Collection album;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final rows = arrange(photos.map((p) => p.ratio).toList(), size.maxWidth);
      return ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: rows.length,
        itemBuilder: (context, index) {
          final row = rows[index];
          return SizedBox(
            height: row.height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = row.start; i < row.end; i++)
                  SizedBox(
                    width: row.height * photos[i].ratio,
                    child: Semantics(
                      label: 'Abrir foto ${i + 1}',
                      button: true,
                      child: GestureDetector(
                        key: ValueKey('flower-$i'),
                        onTap: () => showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) =>
                              FlowerView(photo: photos[i], album: album),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              photos[i].image,
                              cacheWidth: math.max(
                                1,
                                (row.height *
                                        photos[i].ratio *
                                        MediaQuery.devicePixelRatioOf(context))
                                    .ceil(),
                              ),
                              fit: BoxFit.fill,
                              errorBuilder: (_, e, t) =>
                                  const Icon(Icons.broken_image_outlined),
                            ),
                            if (photos[i].pending)
                              const Positioned(
                                right: 5,
                                bottom: 5,
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: sky,
                                  child: Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 18,
                                    color: forest,
                                    semanticLabel: 'Sincronização pendente',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
    },
  );
}
