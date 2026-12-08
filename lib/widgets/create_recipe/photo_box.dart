import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// The cover photo and the step photos in S5. Empty, it is a box to tap
/// to pick a photo; with a photo, it shows it with a remove button.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.photo,
    required this.label,
    required this.height,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? photo;
  final String label;
  final double height;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = BorderRadius.circular(12);
    final photo = this.photo;

    if (photo == null) {
      return InkWell(
        onTap: onPick,
        borderRadius: shape,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: shape,
            border: Border.all(color: colors.outline),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_a_photo),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: shape,
            child: Image.memory(photo, fit: BoxFit.cover),
          ),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: IconButton.filledTonal(
              tooltip: AppLocalizations.of(context).createRemovePhoto,
              icon: const Icon(Icons.close),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}
