import 'package:flutter/material.dart';

enum StoryTone {
  mata('Mata', 0xff112318, 0xff10201b),
  oliva('Oliva', 0xff454721, 0xff262914),
  mel('Mel', 0xff744818, 0xff40270c),
  terracota('Terracota', 0xff833c27, 0xff492113),
  rosa('Rosa antigo', 0xff84465b, 0xff492334),
  vinho('Vinho', 0xff681835, 0xff350e21),
  ameixa('Ameixa', 0xff54345f, 0xff301933),
  lavanda('Lavanda', 0xff62558c, 0xff2f274c),
  oceano('Oceano', 0xff244b76, 0xff102039),
  lago('Lago', 0xff175455, 0xff0d3034),
  cafe('Café', 0xff583c32, 0xff271915),
  grafite('Grafite', 0xff36373b, 0xff131418);

  const StoryTone(this.label, this.start, this.end);
  final String label;
  final int start, end;
  Color get mid => Color(start);
  Color get bottom => Color(end);
  LinearGradient get shade => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, mid.withAlpha(205), bottom.withAlpha(238)],
    stops: const [.44, .75, 1],
  );
}

class StoryPalette extends StatelessWidget {
  const StoryPalette(this.value, this.onChanged, {super.key});
  final StoryTone value;
  final ValueChanged<StoryTone> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 12),
      Text(
        'Cor · ${value.label}',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final tone in StoryTone.values)
              Semantics(
                selected: tone == value,
                child: IconButton(
                  tooltip: tone.label,
                  onPressed: () => onChanged(tone),
                  icon: CircleAvatar(
                    radius: 15,
                    backgroundColor: tone.mid,
                    child: tone == value
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 20,
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
