import '../services/collection.dart';
import 'card_grid.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CollectionSheet extends StatefulWidget {
  const CollectionSheet({
    super.key,
    this.flowers,
    required this.openHeight,
    required this.collection,
    this.closedHeight = 74,
  });
  final double openHeight, closedHeight;
  final Collection collection;
  final Collection? flowers;

  @override
  State<CollectionSheet> createState() => CollectionSheetState();
}

class CollectionSheetState extends State<CollectionSheet> {
  bool open = false;
  void expand() => setState(() => open = true);
  double? dragHeight;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: dragHeight == null
        ? const Duration(milliseconds: 300)
        : Duration.zero,
    curve: Curves.easeInOutCubic,
    height: dragHeight ?? (open ? widget.openHeight : widget.closedHeight),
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
              onVerticalDragStart: (_) =>
                  dragHeight = open ? widget.openHeight : widget.closedHeight,
              onVerticalDragUpdate: (event) => setState(() {
                dragHeight = (dragHeight! - event.delta.dy).clamp(
                  widget.closedHeight,
                  widget.openHeight,
                );
              }),
              onVerticalDragCancel: () => setState(() => dragHeight = null),
              onVerticalDragEnd: (event) => setState(() {
                final movement =
                    dragHeight! -
                    (open ? widget.openHeight : widget.closedHeight);
                if (movement.abs() > 30) {
                  open = movement > 0;
                }
                dragHeight = null;
              }),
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
        if (open || dragHeight != null)
          Positioned(
            top: widget.closedHeight,
            bottom: 0,
            left: 20,
            right: 20,
            child: CardGrid(widget.collection, flowers: widget.flowers),
          ),
      ],
    ),
  );
}
