import 'about_project.dart';
import 'dart:typed_data';
import '../services/gallery.dart';
import 'package:flutter/material.dart';

import '../services/account.dart';
import '../theme/app_theme.dart';
import '../widgets/frame.dart';
import '../widgets/profile_placeholder.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.current,
    required this.onSave,
    required this.onLogout,
    this.onCancel,
  });
  final Profile? current;
  final Future<void> Function(String, Uint8List?) onSave;
  final VoidCallback onLogout;
  final VoidCallback? onCancel;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final name = TextEditingController(text: widget.current?.name);
  Uint8List? photo;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> choose() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final picked = await pickGalleryPhoto(side: 768);
      if (picked != null) photo = picked;
    } catch (_) {
      error = 'Não foi possível abrir essa foto. Escolha outra imagem.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    if (busy) return;
    final value = name.text.trim();
    if (value.isEmpty) {
      setState(() => error = 'Informe seu nome ou apelido.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onSave(value, photo);
    } catch (_) {
      error = 'Não foi possível salvar. Confira sua conexão e tente novamente.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.current != null;
    final image = photo ?? widget.current?.photo;
    return Frame(
      builder: (_) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Container(
            decoration: BoxDecoration(
              color: sky.withValues(alpha: .93),
              borderRadius: BorderRadius.circular(42),
              boxShadow: softShadow,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  edit ? 'Meu perfil' : 'Vamos nos conhecer?',
                  textAlign: TextAlign.center,
                  style: verseStyle,
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: busy ? null : choose,
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: 96,
                        child: FittedBox(
                          child: ProfilePlaceholder(photo: image),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        image == null
                            ? 'Adicionar foto (opcional)'
                            : 'Trocar foto',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Como você gostaria de ser chamada(o)?',
                  style: greetingStyle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: name,
                  enabled: !busy,
                  textCapitalization: TextCapitalization.words,
                  onSubmitted: (_) => save(),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    labelText: 'Seu nome ou apelido',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                    ),
                  ),
                ),
                if (error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: busy ? null : save,
                    child: busy
                        ? const CircularProgressIndicator()
                        : Text(edit ? 'Salvar alterações' : 'Continuar'),
                  ),
                ),
                if (edit)
                  TextButton(
                    onPressed: busy ? null : widget.onCancel,
                    child: const Text('Cancelar'),
                  ),
                const Divider(),
                if (edit)
                  TextButton.icon(
                    onPressed: busy ? null : () => showProject(context),
                    icon: Icon(
                      testPix.isEmpty
                          ? Icons.info_outline
                          : Icons.card_giftcard_rounded,
                    ),
                    label: const Text('Sobre o Butterfly GO!'),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : widget.onLogout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sair da conta'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
