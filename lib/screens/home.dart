import '../widgets/profile_placeholder.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/frame.dart';
import '../widgets/collection_sheet.dart';

const exampleName = 'Ana';
String greeting(int hour, String name) {
  final period = hour < 5 || hour >= 18
      ? 'Boa noite'
      : hour < 12
      ? 'Bom dia'
      : 'Boa tarde';
  return '$period, $name!';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Frame(
    builder: (height) {
      final buttonTop = (height - 80) * 410 / 767 + 80;
      return Stack(
        children: [
          const _Header(),
          Positioned(
            top: 80 + (buttonTop - 80 - 257) * 95 / 153,
            left: 81,
            child: Container(
              width: 239,
              height: 257,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 48, right: 20),
              decoration: BoxDecoration(
                color: sky,
                boxShadow: softShadow,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '“O Senhor é\nmeu Pastor, e\nnada me\nfaltará”',
                      style: verseStyle,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Salmos 23:1',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        color: Colors.black,
                        fontSize: 15,
                        height: 1.2,
                        letterSpacing: 0.45,
                        fontVariations: [FontVariation('wght', 700)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: buttonTop,
            left: 19,
            child: _CameraButton(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CameraScreen()),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CollectionSheet(
              initialOpen: true,
              openHeight: height - buttonTop - 91,
            ),
          ),
        ],
      );
    },
  );
}

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});
  @override
  Widget build(BuildContext context) => Frame(
    builder: (height) => Stack(
      children: [
        const _Header(),
        Positioned(
          top: 99,
          right: 16,
          child: IconButton(
            tooltip: 'Fechar',
            onPressed: () => Navigator.pop(context),
            icon: Image.asset('assets/images/fechar.png', width: 28),
          ),
        ),
        Positioned(
          top: 148,
          left: 19,
          width: 362,
          bottom: 176,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xffcfdac3),
              borderRadius: BorderRadius.circular(30),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/images/visor.png',
              width: 82,
              semanticLabel: 'Espaço reservado para o visor',
            ),
          ),
        ),
        const Positioned(bottom: 95, left: 19, child: _CameraButton()),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: CollectionSheet(
            openHeight: height * 266 / 847,
            closedHeight: 65,
          ),
        ),
      ],
    ),
  );
}

class _CameraButton extends StatelessWidget {
  const _CameraButton({this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: 'Câmera',
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 362,
        height: 65,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: forest,
          boxShadow: softShadow,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Image.asset('assets/images/icone-camera.png', width: 65),
      ),
    ),
  );
}

class _Header extends StatefulWidget {
  const _Header();
  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  int hour = DateTime.now().hour;
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(minutes: 1), (_) {
      final now = DateTime.now().hour;
      if (hour != now) setState(() => hour = now);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 80,
    color: sky,
    child: Stack(
      children: [
        const Positioned(left: 22, top: 9, child: ProfilePlaceholder()),
        Positioned(
          left: 99,
          right: 72,
          top: 29,
          child: Text(
            greeting(hour, exampleName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: greetingStyle,
          ),
        ),
        Positioned(
          left: 332,
          top: 30,
          child: Image.asset(
            'assets/images/icone-menu.png',
            width: 44,
            semanticLabel: 'Menu',
          ),
        ),
      ],
    ),
  );
}
