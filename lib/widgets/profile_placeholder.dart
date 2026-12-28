import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProfilePlaceholder extends StatelessWidget {
  const ProfilePlaceholder({super.key, this.photo});
  final Uint8List? photo;
  @override
  Widget build(BuildContext context) => Semantics(
    label: photo == null ? 'Perfil sem foto' : 'Foto do perfil',
    child: SizedBox.square(
      dimension: 62,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xffcfdac3),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: softShadow,
              ),
              child: photo != null
                  ? ClipOval(
                      child: Image.memory(
                        photo!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, e, t) =>
                            const Icon(Icons.person_outline_rounded),
                      ),
                    )
                  : const Icon(
                      Icons.person_outline_rounded,
                      color: forest,
                      size: 34,
                    ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: forest,
                border: Border.all(color: sky, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
