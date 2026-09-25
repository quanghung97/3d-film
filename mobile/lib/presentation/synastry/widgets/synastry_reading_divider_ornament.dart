import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// The centered decorative rule between the highlights and analysis cards
/// (Figma `493:12322`, 244x23). Purely decorative and non-interactive, so it
/// carries no semantics label.
class SynastryReadingDividerOrnament extends StatelessWidget {
  const SynastryReadingDividerOrnament({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Assets.images.synastry.iconSynastryDividerOrnament.svg(
      key: SynastryKey.readingDividerOrnament,
      width: 244.r,
      height: 23.r,
    ),
  );
}
