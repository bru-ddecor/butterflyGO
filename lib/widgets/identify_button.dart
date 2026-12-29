import 'dart:async';
import 'package:flutter/material.dart';
import '../services/identification.dart';
import '../services/collection.dart';
import '../theme/app_theme.dart';

class IdentifyButton extends StatefulWidget {
  const IdentifyButton(
    this.card,
    this.collection, {
    super.key,
    required this.onOutcome,
    this.service = const SupabaseIdentification(),
  });
  final ValueChanged<bool> onOutcome;
  final Sighting card;
  final Collection collection;
  final IdentificationService service;
  @override
  State<IdentifyButton> createState() => _IdentifyButtonState();
}

class _IdentifyButtonState extends State<IdentifyButton> {
  bool open = false;
  Future<void> show() async {
    if (open) return;
    open = true;
    try {
      final applied = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: const Color(0xfffaf9ef),
        builder: (_) =>
            _IdentifySheet(widget.card, widget.collection, widget.service),
      );
      if (mounted && applied != null) widget.onOutcome(applied);
    } finally {
      open = false;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton.icon(
        onPressed: show,
        onLongPress: show,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        icon: const Icon(Icons.smart_toy_outlined),
        label: const Text('Identificar com IA'),
      ),
      const SizedBox(height: 6),
      const Text(
        'Consulte sua cota antes de enviar a foto.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: forest),
      ),
    ],
  );
}

class _IdentifySheet extends StatefulWidget {
  const _IdentifySheet(this.card, this.collection, this.service);
  final Sighting card;
  final Collection collection;
  final IdentificationService service;
  @override
  State<_IdentifySheet> createState() => _IdentifySheetState();
}

class _IdentifySheetState extends State<_IdentifySheet> {
  Quota? quota;
  Suggestion? suggestion;
  String? error;
  bool checking = true, loading = false, saving = false;
  Timer? renewal;
  @override
  void initState() {
    super.initState();
    check();
  }

  @override
  void dispose() {
    renewal?.cancel();
    super.dispose();
  }

  Future<void> check({String? notice}) async {
    renewal?.cancel();
    setState(() {
      checking = true;
      error = notice;
      quota = null;
    });
    try {
      if (widget.card.pending) {
        throw const IdentificationError(
          'A foto precisa sincronizar primeiro. Conecte-se à internet e reabra o card.',
        );
      }
      final q = await widget.service.quota(widget.card);
      if (!mounted) return;
      quota = q;
      final delay = q.resetAt.difference(DateTime.now());
      if (delay > Duration.zero) {
        renewal = Timer(delay + const Duration(seconds: 1), () => check());
      }
    } catch (e) {
      error =
          notice ??
          (e is IdentificationError
              ? e.message
              : 'Confira a conexão e tente novamente.');
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  Future<void> identify() async {
    final q = quota;
    if (loading || checking || q == null || !q.available) return;
    if (!q.resetAt.isAfter(DateTime.now())) return check();
    renewal?.cancel();
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await widget.service.identify(widget.card);
      if (!mounted) return;
      if (result.title.isEmpty) {
        Navigator.pop(context, false);
        return;
      }
      setState(() {
        suggestion = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      loading = false;
      await check(
        notice: e is IdentificationError
            ? e.message
            : 'Não foi possível identificar. Seu card foi preservado.',
      );
    }
  }

  Future<void> apply() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final current = widget.collection.items
          .where((c) => c.id == widget.card.id)
          .firstOrNull;
      if (current == null ||
          current.path != widget.card.path ||
          current.title != widget.card.title ||
          current.row['description'] != widget.card.row['description']) {
        throw const IdentificationError(
          'O card foi alterado. Reabra para revisar.',
        );
      }
      await widget.collection.edit(
        current.id,
        suggestion!.title,
        suggestion!.description,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = e is IdentificationError
              ? e.message
              : 'Não foi possível salvar. Tente novamente.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = quota, r = suggestion;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.smart_toy_outlined, size: 32, color: forest),
            const SizedBox(height: 8),
            Text(
              r != null
                  ? 'Sugestão para o card'
                  : loading
                  ? 'Identificando…'
                  : 'Identificar com IA',
              textAlign: TextAlign.center,
              style: verseStyle.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 18),
            if (checking || loading) ...[
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              Text(
                loading
                    ? 'Analisando a foto. Se cancelar, o card ficará como está. O envio já pode ter usado uma tentativa.'
                    : 'Consultando sua cota…',
                textAlign: TextAlign.center,
              ),
            ] else if (r != null) ...[
              Text(r.title, style: greetingStyle),
              const SizedBox(height: 12),
              Text(
                r.description,
                style: const TextStyle(fontSize: 16, height: 1.35),
              ),
              if (r.category != null &&
                  r.category!.key != widget.card.row['category'])
                const Text(
                  '\nA sugestão difere da categoria escolhida. A categoria do card será mantida.',
                ),
              const SizedBox(height: 16),
              const Text(
                'Ao aplicar, o título e a descrição atuais serão substituídos. Suas anotações ficam como estão.',
                style: TextStyle(color: forest),
              ),
              FilledButton(
                onPressed: saving ? null : apply,
                child: const Text('Aplicar ao card'),
              ),
            ] else if (q != null) ...[
              _QuotaBar(q),
              const SizedBox(height: 14),
              if (q.available) ...[
                const Text(
                  'Ao confirmar, esta foto será enviada ao Gemini. No plano gratuito, o Google pode usá-la para melhorar seus produtos. Evite fotos com pessoas ou dados pessoais.',
                  style: TextStyle(color: forest, height: 1.4),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Cada envio usa uma tentativa. A identificação pode conter erros.',
                ),
              ] else if (q.remaining == 0)
                const Text(
                  'Sua cota de hoje acabou. Volte após a renovação. Seu card continua salvo.',
                )
              else if (error == null)
                const Text(
                  'A identificação está temporariamente indisponível. Tente mais tarde.',
                ),
            ],
            if (error != null) ...[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(error!, style: const TextStyle(color: forest)),
              ),
            ],
            if (!checking && !loading && r == null) ...[
              const SizedBox(height: 16),
              if (q != null)
                FilledButton(
                  onPressed: q.available ? identify : null,
                  child: const Text('Identificar com IA'),
                ),
              if ((q == null || q.temporary) && !widget.card.pending)
                TextButton(
                  onPressed: check,
                  child: const Text('Consultar cota novamente'),
                ),
            ],
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: Text(loading || r != null ? 'Cancelar' : 'Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuotaBar extends StatelessWidget {
  const _QuotaBar(this.quota);
  final Quota quota;
  @override
  Widget build(BuildContext context) {
    final d = quota.resetAt.toLocal();
    String pad(int n) => n.toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${quota.remaining} de ${quota.limit} disponíveis',
          style: greetingStyle,
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: 1 - quota.remaining / quota.limit,
          minHeight: 9,
          borderRadius: BorderRadius.circular(6),
          color: forest,
          backgroundColor: const Color(0xffdce6ce),
          semanticsLabel: 'Cota utilizada',
        ),
        const SizedBox(height: 8),
        Text(
          'Renova em ${pad(d.day)}/${pad(d.month)} às ${pad(d.hour)}:${pad(d.minute)} (horário local).',
          style: const TextStyle(color: forest),
        ),
      ],
    );
  }
}
