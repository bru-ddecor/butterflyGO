import 'package:flutter/material.dart';
import '../services/collection.dart';
import '../theme/app_theme.dart';

Future<ImageProvider?> pickCollagePhoto(
  BuildContext context,
  List<Sighting> cards,
  List<Sighting> flowers,
) => showModalBottomSheet<ImageProvider>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: const Color(0xfffaf8ef),
  builder: (context) => FractionallySizedBox(
    heightFactor: .68,
    child: DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Text('Escolher foto', style: greetingStyle),
          const TabBar(
            tabs: [
              Tab(text: 'Bichinhos'),
              Tab(text: 'Flores'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final items in [cards, flowers])
                  items.isEmpty
                      ? const Center(child: Text('Ainda não há fotos aqui.'))
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 5,
                                crossAxisSpacing: 5,
                              ),
                          itemBuilder: (context, index) {
                            final file = items[index].image;
                            return Semantics(
                              button: true,
                              label: 'Escolher foto ${index + 1}',
                              child: GestureDetector(
                                onTap: () => Navigator.pop(
                                  context,
                                  ResizeImage(
                                    FileImage(file),
                                    width: 1440,
                                    height: 1440,
                                    policy: ResizeImagePolicy.fit,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    file,
                                    fit: BoxFit.cover,
                                    cacheWidth: 320,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.broken_image_outlined),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);
