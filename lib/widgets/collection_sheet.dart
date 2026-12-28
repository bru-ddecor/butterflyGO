import '../services/collection.dart';
import 'card_grid.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CollectionSheet extends StatefulWidget {
  const CollectionSheet({
    super.key,
    required this.openHeight,
    required this.collection,
    this.closedHeight = 74,
  });
  final double openHeight, closedHeight;
  final Collection collection;

  @override
  State<CollectionSheet> createState() => CollectionSheetState();
}

class CollectionSheetState extends State<CollectionSheet> {
  bool open = false;
  void expand() => setState(() => open = true);
  double drag = 0;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeInOutCubic,
    height: open ? widget.openHeight : widget.closedHeight,
    decoration: const BoxDecoration(
      color: forest,
      boxShadow: softShadow,
      borderRadius: BorderRadius.vertical(top: Radius.elliptical(52, 36)),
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
                      width: 55,
                      height: 5,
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
            top: widget.closedHeight,
            bottom: 0,
            left: 20,
            right: 20,
            child: CardGrid(widget.collection),
          ),
      ],
    ),
  );
}
