import '../services/account.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/frame.dart';
import '../widgets/collection_sheet.dart';
import '../widgets/profile_placeholder.dart';

import '../widgets/verse_card.dart';

String greeting(int hour, [String? displayName]) {
  final period = hour < 5 || hour >= 18
      ? 'Boa noite'
      : hour < 12
      ? 'Bom dia'
      : 'Boa tarde';
  final name = displayName?.trim();
  return name == null || name.isEmpty ? '$period!' : '$period, $name!';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.profile, required this.onEdit});
  final Profile profile;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Frame(
    builder: (height) {
      final buttonTop = height * .62;
      return Stack(
        children: [
          _Header(profile: profile, onEdit: onEdit),
          Positioned(
            top: 104,
            left: 24,
            right: 24,
            bottom: height - buttonTop + 28,
            child: const VerseCard(),
          ),
          Positioned(
            top: buttonTop,
            left: 19,
            child: _CameraButton(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CameraScreen(profile: profile),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CollectionSheet(openHeight: height - buttonTop - 91),
          ),
        ],
      );
    },
  );
}

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key, required this.profile});
  final Profile profile;
  @override
  Widget build(BuildContext context) => Frame(
    builder: (height) => Stack(
      children: [
        _Header(profile: profile),
        Positioned(
          top: 99,
          right: 16,
          child: IconButton(
            tooltip: 'Fechar',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, size: 32, color: forest),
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
              borderRadius: BorderRadius.circular(40),
              boxShadow: softShadow,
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
          borderRadius: BorderRadius.circular(33),
        ),
        child: Image.asset('assets/images/icone-camera.png', width: 65),
      ),
    ),
  );
}

class _Header extends StatefulWidget {
  const _Header({required this.profile, this.onEdit});
  final Profile profile;
  final VoidCallback? onEdit;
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
  Widget build(BuildContext context) => SizedBox(
    height: 80,

    child: Stack(
      children: [
        Positioned(
          left: 22,
          top: 9,
          child: Semantics(
            button: widget.onEdit != null,
            label: widget.onEdit == null ? null : "Editar perfil",
            child: GestureDetector(
              onTap: widget.onEdit,
              child: ProfilePlaceholder(photo: widget.profile.photo),
            ),
          ),
        ),
        Positioned(
          left: 99,
          right: 24,
          top: 29,
          child: Text(
            greeting(hour, widget.profile.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: greetingStyle,
          ),
        ),
      ],
    ),
  );
}
