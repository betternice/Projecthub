import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/responsive.dart';
import '../theme.dart';

class ContentRail extends StatelessWidget {
  const ContentRail({
    super.key,
    required this.title,
    required this.children,
    this.padding,
  });

  final String title;
  final List<Widget> children;
  final EdgeInsets? padding;

  KeyEventResult _leaveHorizontally(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final focus = FocusManager.instance.primaryFocus ?? node;
    // Horizontal ListView traps D-pad — force vertical focus out to next/prev rail.
    if (key == LogicalKeyboardKey.arrowDown) {
      final moved = focus.focusInDirection(TraversalDirection.down);
      return moved ? KeyEventResult.handled : KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      final moved = focus.focusInDirection(TraversalDirection.up);
      return moved ? KeyEventResult.handled : KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final pad = padding ?? R.railPadding(context);
    final phone = R.isPhone(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(pad.left, 0, pad.right, phone ? 8 : 10),
          child: Text(title, style: bodyStyle(size: phone ? 16 : 18, weight: FontWeight.w700)),
        ),
        SizedBox(
          height: R.railHeight(context),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _leaveHorizontally,
            child: ListView.separated(
              padding: pad,
              scrollDirection: Axis.horizontal,
              scrollCacheExtent: const ScrollCacheExtent.pixels(800),
              itemCount: children.length,
              separatorBuilder: (_, __) => SizedBox(width: phone ? 10 : 14),
              itemBuilder: (_, index) => children[index],
            ),
          ),
        ),
      ],
    );
  }
}
