import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/frame.dart';
import 'home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder<void>(
          pageBuilder: (_, animation, secondary) => const SignUpScreen(),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (_, animation, secondary, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const _Welcome();
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});
  @override
  Widget build(BuildContext context) => const _Welcome(signUp: true);
}

class _Welcome extends StatelessWidget {
  const _Welcome({this.signUp = false});
  final bool signUp;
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
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    ),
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
