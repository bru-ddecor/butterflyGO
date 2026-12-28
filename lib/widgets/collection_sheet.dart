import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CollectionSheet extends StatefulWidget {
  const CollectionSheet({
    super.key,
    required this.openHeight,
    this.closedHeight = 74,
    this.initialOpen = false,
  });
  final double openHeight, closedHeight;
  final bool initialOpen;
  @override
  State<CollectionSheet> createState() => _CollectionSheetState();
}

class _CollectionSheetState extends State<CollectionSheet> {
  late bool open = widget.initialOpen;
  double drag = 0;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOut,
    height: open ? widget.openHeight : widget.closedHeight,
    decoration: const BoxDecoration(
      color: forest,
      borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
    ),
    child: Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: widget.closedHeight,
          child: Semantics(
            button: true,
            expanded: open,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => open = !open),
              onVerticalDragStart: (_) => drag = 0,
              onVerticalDragUpdate: (event) => drag += event.delta.dy,
              onVerticalDragEnd: (event) {
                final speed = drag != 0 ? drag : event.primaryVelocity ?? 0;
                if (speed != 0) setState(() => open = speed < 0);
              },
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 13,
                    child: Container(
                      width: 84,
                      height: 7,
                      decoration: BoxDecoration(
                        color: const Color(0xffd9d9d9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 37,
                    child: Text('COLEÇÃO', style: label),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Positioned(
            left: 10,
            right: 10,
            top: widget.openHeight / 2,
            child: Text(
              'Fotografe seu primeiro inseto!',
              textAlign: TextAlign.center,
              style: label.copyWith(
                fontSize: 18,
                fontVariations: const [FontVariation("wght", 400)],
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
      ],
    ),
  );
}
