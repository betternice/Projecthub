import 'package:flutter/material.dart';

import '../layout/responsive.dart';
import '../theme.dart';

/// Vertical poster/folder gallery for library + folder browsing (not side rails).
class ContentGallery extends StatelessWidget {
  const ContentGallery({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.maxCrossAxisExtent,
    // โปสเตอร์ ~2:3 + ช่องว่าง + ชื่อ/subtitle — ให้สูงพอไม่ล้นเศษพิกเซล
    this.childAspectRatio = 0.52,
    this.padding,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double? maxCrossAxisExtent;
  final double childAspectRatio;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 0) return const SizedBox.shrink();
    final pad = padding ?? R.galleryPadding(context);
    final phone = R.isPhone(context);
    final extent = maxCrossAxisExtent ?? R.galleryExtent(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(pad.left, phone ? 8 : 10, pad.right, phone ? 8 : 10),
          child: Text(title, style: bodyStyle(size: phone ? 16 : 18, weight: FontWeight.w700)),
        ),
        Padding(
          padding: pad,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: extent,
              mainAxisSpacing: phone ? 12 : 14,
              crossAxisSpacing: phone ? 10 : 12,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: itemBuilder,
          ),
        ),
      ],
    );
  }
}
