import 'dart:async';
import 'package:flutter/material.dart';
import '../services/account.dart';
import '../theme/app_theme.dart';
import 'profile_placeholder.dart';

String greeting(int hour, [String? displayName]) {
  final period = hour < 5 || hour >= 18
      ? 'Boa noite'
      : hour < 12
      ? 'Bom dia'
      : 'Boa tarde';
  final name = displayName?.trim();
  return name == null || name.isEmpty ? '$period!' : '$period, $name!';
}

class ProfileHeader extends StatefulWidget {
  const ProfileHeader({super.key, required this.profile, this.onEdit});
  final Profile profile;
  final VoidCallback? onEdit;
  @override
  State<ProfileHeader> createState() => ProfileHeaderState();
}

class ProfileHeaderState extends State<ProfileHeader> {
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
