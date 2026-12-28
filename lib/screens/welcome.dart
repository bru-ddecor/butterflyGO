import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/frame.dart';

class Welcome extends StatelessWidget {
  const Welcome({super.key, this.onGoogle});
  final VoidCallback? onGoogle;
  bool get signUp => onGoogle != null;
  @override
  Widget build(BuildContext context) => Frame(
    photo: true,
    builder: (height) => Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: 402,
        height: signUp ? height * 463 / 874 : 155,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xaf93ab70), Color(0xee435036)],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(78),
            topRight: Radius.circular(32),
          ),
          image: signUp
              ? const DecorationImage(
                  image: AssetImage('assets/images/textura.png'),
                  repeat: ImageRepeat.repeat,
                  opacity: 0.38,
                )
              : null,
        ),
        child: Stack(
          children: [
            Positioned(
              left: 96,
              top: signUp ? 22 : 24,
              child: Image.asset(
                'assets/images/logo-butterfly-go.png',
                width: 211,
                semanticLabel: 'Butterfly GO!',
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: signUp ? 20 : 5,
              child: const Text(
                'Desenvolvido por Bruna Tironi',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xbaffffff),
                  fontSize: 11,
                  letterSpacing: .55,
                  height: 1.25,
                ),
              ),
            ),
            if (signUp) ...[
              const Positioned(
                left: 0,
                right: 0,
                top: 203,
                child: Text(
                  'SIGN UP WITH',
                  textAlign: TextAlign.center,
                  style: label,
                ),
              ),
              Positioned(
                top: 228,
                left: 135,
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onGoogle,
                    child: Center(
                      heightFactor: 48 / 43,
                      child: Container(
                        width: 132,
                        height: 43,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: softShadow,
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 7),
                            Image.asset(
                              'assets/images/icone-google.png',
                              width: 48,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'Google',
                              style: label.copyWith(
                                color: forest,
                                fontSize: 15,
                                letterSpacing: 0.1,
                                fontWeight: FontWeight.w700,
                                fontVariations: const [
                                  FontVariation("wght", 750),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
