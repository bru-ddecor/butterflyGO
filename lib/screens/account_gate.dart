import 'dart:async';
import 'package:flutter/material.dart';
import '../services/account.dart';
import 'home.dart';
import 'profile_screen.dart';
import 'welcome.dart';

class AccountGate extends StatefulWidget {
  const AccountGate({super.key, required this.account});
  final Account account;
  @override
  State<AccountGate> createState() => _AccountGateState();
}

class _AccountGateState extends State<AccountGate> {
  Account get account => widget.account;
  late final StreamSubscription<String?> subscription;
  late final Timer splashTimer;
  bool splash = true, launching = false, editing = false;
  String? id;
  Future<Profile?>? pending;
  @override
  void initState() {
    super.initState();
    id = account.userId;
    if (id != null) pending = account.load(id!);
    splashTimer = Timer(
      const Duration(seconds: 2),
      () => setState(() => splash = false),
    );
    subscription = account.changes.listen(
      (next) {
        if (!mounted || next == id) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
        setState(() {
          id = next;
          editing = false;
          splash = false;
          pending = next == null ? null : account.load(next);
        });
      },
      onError: (Object error) =>
          notify('Não foi possível validar a sessão. Tente novamente.'),
    );
  }

  void notify(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> login() async {
    if (launching) return;
    launching = true;
    try {
      await account.login();
    } catch (_) {
      notify(
        'Não foi possível abrir o Google. Confira a conexão e tente de novo.',
      );
    } finally {
      launching = false;
    }
  }

  Future<void> logout() async {
    try {
      await account.logout();
    } catch (_) {
      notify('Não foi possível sair. Tente de novo.');
    }
  }

  @override
  void dispose() {
    subscription.cancel();
    splashTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = id;
    if (uid == null) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: splash
            ? const Welcome()
            : Welcome(key: const ValueKey('login'), onGoogle: login),
      );
    }
    return FutureBuilder<Profile?>(
      key: ValueKey(uid),
      future: pending,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Welcome();
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Não foi possível carregar seu perfil.'),
                  FilledButton(
                    onPressed: () => setState(() {
                      pending = account.load(uid);
                    }),
                    child: const Text('Tentar novamente'),
                  ),
                  TextButton(onPressed: logout, child: const Text('Sair')),
                ],
              ),
            ),
          );
        }
        final profile = snapshot.data;
        if (profile == null || editing) {
          return ProfileScreen(
            current: profile,
            onLogout: logout,
            onCancel: editing ? () => setState(() => editing = false) : null,
            onSave: (name, photo) async {
              final saved = await account.save(uid, name, profile, photo);
              if (!mounted || id != uid) return;
              setState(() {
                pending = Future.value(saved);
                editing = false;
              });
            },
          );
        }
        return HomeScreen(
          createFlowers: () => account.flowers(uid),
          createCollection: () => account.collection(uid),
          profile: profile,
          onEdit: () => setState(() => editing = true),
        );
      },
    );
  }
}
