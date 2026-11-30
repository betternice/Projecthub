import 'package:flutter/material.dart';

import '../layout/responsive.dart';
import '../theme.dart';
import 'tv_focus.dart';

/// Secondary-screen header that stays usable on phone widths.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing = const [],
    this.hint,
    this.backAutofocus = true,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> trailing;
  final String? hint;
  final bool backAutofocus;

  @override
  Widget build(BuildContext context) {
    final phone = R.isPhone(context);
    final pad = R.pagePad(context);

    final back = TvButton(
      label: 'กลับ',
      filled: false,
      autofocus: backAutofocus,
      onPressed: onBack,
    );

    final titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: displayStyle(size: phone ? 24 : 34),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(pad, phone ? 12 : 20, pad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone) ...[
            Row(
              children: [
                back,
                const SizedBox(width: 12),
                Expanded(child: titleText),
              ],
            ),
            if (trailing.isNotEmpty) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < trailing.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      trailing[i],
                    ],
                  ],
                ),
              ),
            ],
          ] else
            Row(
              children: [
                back,
                const SizedBox(width: 24),
                Expanded(child: titleText),
                for (var i = 0; i < trailing.length; i++) ...[
                  if (i == 0) const SizedBox(width: 12),
                  if (i > 0) const SizedBox(width: 12),
                  trailing[i],
                ],
              ],
            ),
          if (hint != null && hint!.isNotEmpty) ...[
            SizedBox(height: phone ? 10 : 12),
            Text(hint!, style: bodyStyle(size: phone ? 14 : 16, color: themeMuted)),
          ],
        ],
      ),
    );
  }
}
