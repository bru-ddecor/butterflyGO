import 'package:flutter/material.dart';

class EmptyCollection extends StatelessWidget {
  const EmptyCollection({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: SizedBox(
        width: 268,
        child: Text(
          'Nenhum bichinho por aqui ainda. Tire sua primeira foto e comece sua coleção.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 17,
            fontVariations: [FontVariation('wght', 550)],
            height: 1.45,
            color: Colors.white,
            letterSpacing: 0,
          ),
        ),
      ),
    ),
  );
}
