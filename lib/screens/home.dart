import '../services/verses.dart';
import 'flowers.dart';
import '../services/account.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/frame.dart';
import '../widgets/collection_sheet.dart';
import '../widgets/header.dart';
import 'camera_screen.dart';
import '../services/collection.dart';

import '../widgets/verse_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.createCollection,
    required this.createFlowers,
    this.verseProvider,
    required this.profile,
    required this.onEdit,
  });
  final VerseProvider? verseProvider;
  final Profile profile;
  final VoidCallback onEdit;
  final Collection Function() createCollection, createFlowers;
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> with WidgetsBindingObserver {
  final sheet = GlobalKey<CollectionSheetState>();
  late final Collection collection, flowers;
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    collection = widget.createCollection();
    flowers = widget.createFlowers();
    unawaited(flowers.open());
    unawaited(collection.open());
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      collection.sync();
      flowers.sync();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(collection.sync(refresh: true));
      unawaited(flowers.sync(refresh: true));
    }
  }

  @override
  void dispose() {
    timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    flowers.dispose();
    collection.dispose();
    super.dispose();
  }

  Future<void> openCamera() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CameraScreen(
          profile: widget.profile,
          collection: collection,
          flowers: flowers,
        ),
      ),
    );
    if (mounted && added == true) sheet.currentState?.expand();
  }

  @override
  Widget build(BuildContext context) => Frame(
    builder: (height) {
      final buttonTop = height * .62;
      return Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 54),
            child: ProfileHeader(
              profile: widget.profile,
              onEdit: widget.onEdit,
            ),
          ),
          Positioned(
            top: 16,
            right: 22,
            child: FlowerButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FlowerAlbum(album: flowers),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 104,
            left: 24,
            right: 24,
            bottom: height - buttonTop + 28,
            child: VerseCard(
              provider: widget.verseProvider ?? NviProvider.home,
            ),
          ),
          Positioned(
            top: buttonTop,
            left: 19,
            child: _CameraButton(onTap: openCamera),
          ),
          Positioned(
            top: buttonTop + 65,
            bottom: 74,
            left: 0,
            right: 0,
            child: Center(
              child: Opacity(
                opacity: .76,
                child: Image.asset(
                  'assets/images/logo-butterfly-go.png',
                  width: 126,
                  semanticLabel: 'Butterfly GO!',
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CollectionSheet(
              key: sheet,
              collection: collection,
              flowers: flowers,
              openHeight: height - 4,
            ),
          ),
        ],
      );
    },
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
