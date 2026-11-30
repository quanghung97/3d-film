import 'package:flutter/material.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Loading indicator shown while the current account chart is read.
class Astara3dLoadingState extends StatelessWidget {
  const Astara3dLoadingState({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: CircularProgressIndicator(key: Astara3dKey.loadingIndicator),
  );
}
