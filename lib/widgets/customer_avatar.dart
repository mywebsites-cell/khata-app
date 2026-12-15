import 'dart:io';

import 'package:flutter/material.dart';

/// Displays a customer's photo or a styled initial badge when no photo is set.
class CustomerAvatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final String? photoPath;
  final File? localFile;
  final double radius;

  const CustomerAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.photoPath,
    this.localFile,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    ImageProvider? imageProvider;
    if (localFile != null) {
      imageProvider = FileImage(localFile!);
    } else if (photoPath != null && photoPath!.isNotEmpty) {
      imageProvider = FileImage(File(photoPath!));
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      imageProvider = NetworkImage(photoUrl!);
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: imageProvider,
      child: imageProvider == null
          ? Text(
              initial,
              style: TextStyle(
                fontSize: radius * 0.8,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            )
          : null,
    );
  }
}
