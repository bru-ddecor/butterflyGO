import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/album_flower.dart';

const testPix = String.fromEnvironment('BUTTERFLY_PIX');

Future<void> showProject(BuildContext context, {String pix = testPix}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xfffdf9ef),
      showDragHandle: true,
      builder: (_) => ProjectSheet(pix.trim()),
    );

class ProjectSheet extends StatefulWidget {
  const ProjectSheet(this.pix, {super.key});
  final String pix;
  @override
  State<ProjectSheet> createState() => _ProjectSheetState();
}

class _ProjectSheetState extends State<ProjectSheet> {
  String? feedback;

  Future<void> copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.pix));
      if (mounted) setState(() => feedback = 'Chave Pix copiada.');
    } on PlatformException {
      if (mounted) {
        setState(() => feedback = 'Selecione a chave acima para copiar.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AlbumFlower(size: 56),
          const SizedBox(height: 12),
          const Text(
            'Por trás do Butterfly GO!',
            textAlign: TextAlign.center,
            style: verseStyle,
          ),
          const SizedBox(height: 16),
          const Text(
            'Oi! Eu sou a Bruna Tironi, desenvolvedora do Butterfly GO!\n\nCriei este app para guardar os pequenos encontros das minhas caminhadas e compartilhar um pouquinho da beleza da criação de Deus. Espero que cada foto ajude você a lembrar de um momento especial também.',
            style: TextStyle(fontSize: 16, height: 1.45, color: forest),
          ),
          const SizedBox(height: 16),
          Text(
            'Com carinho, Bruna',
            style: verseStyle.copyWith(
              fontSize: 20,
              fontStyle: FontStyle.italic,
            ),
          ),
          if (widget.pix.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xffedf0de),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const Text('Apoie este projeto', style: greetingStyle),
                  const SizedBox(height: 8),
                  const Text(
                    'Se quiser apoiar meu trabalho, você pode contribuir pelo Pix. É opcional e o app continua gratuito para todos.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    widget.pix,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: forest,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: copy,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copiar chave Pix'),
                  ),
                  if (feedback != null)
                    Semantics(liveRegion: true, child: Text(feedback!)),
                ],
              ),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
        ],
      ),
    ),
  );
}
