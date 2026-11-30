import 'package:flutter/material.dart';

import '../format.dart';
import '../layout/responsive.dart';
import '../library/overview.dart';
import '../metadata/tmdb.dart';
import '../models.dart';
import '../onedrive/graph.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/remote_art.dart';
import '../widgets/tv_focus.dart';
import 'player_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.item,
    this.match,
    this.accountId,
    this.accountLabel,
    this.libraryRef,
  });

  final DriveItem item;
  final MediaMatch? match;
  final String? accountId;
  final String? accountLabel;
  final LibraryRef? libraryRef;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  MediaDetail? _detail;
  var _busy = false;
  String? _error;
  late LibraryRef _ref;

  @override
  void initState() {
    super.initState();
    _ref = widget.libraryRef ??
        refFromItem(
          widget.item,
          accountId: widget.accountId,
          accountLabel: widget.accountLabel,
        );
    final match = widget.match;
    if (match != null) {
      _detail = MediaDetail(match: match, runtime: null, cast: const [], genres: const [], director: null);
      _ref = _ref.copyWith(
        title: match.title,
        posterUrl: match.posterUrl ?? _ref.posterUrl,
        backdropUrl: match.backdropUrl,
        year: match.year ?? _ref.year,
        overview: match.overview,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load({MediaMatch? preferred, bool bypassCache = false}) async {
    final app = AppScope.of(context);
    final found = preferred ??
        widget.match ??
        await lookupMedia(widget.item.name, app.tmdbKey, libraryKey: _ref.key);
    if (!mounted || found == null) return;
    final next = await lookupDetail(found, app.tmdbKey, bypassCache: bypassCache);
    if (!mounted) return;
    setState(() {
      _detail = next;
      _ref = _ref.copyWith(
        title: next.title,
        posterUrl: next.posterUrl ?? _ref.posterUrl,
        backdropUrl: next.backdropUrl ?? _ref.backdropUrl,
        year: next.year ?? _ref.year,
        overview: next.overview ?? _ref.overview,
      );
    });
  }

  Future<void> _play(String title, {bool resume = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = AppScope.of(context);
    final progress = app.progressFor(_ref.key);
    final startAt = resume ? (progress?.positionMs ?? 0) : 0;
    try {
      if (widget.item.isLocal || _ref.isLocal) {
        final path = widget.item.localPath ?? _ref.localPath!;
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PlayerScreen(
              title: title,
              filePath: path,
              libraryRef: _ref,
              startAtMs: startAt,
            ),
          ),
        );
      } else {
        final token = await app.getToken(accountId: _ref.accountId ?? widget.accountId);
        final url = await getPlaybackUrl(token, widget.item.id);
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PlayerScreen(
              title: title,
              url: url,
              libraryRef: _ref,
              startAtMs: startAt,
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleFavorite() async {
    await AppScope.of(context).toggleFavorite(_ref);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final parsed = presentTitle(widget.item.name);
    final detail = _detail;
    final title = detail?.title ?? _ref.title;
    final year = detail?.year ?? _ref.year ?? parsed.year;
    final runtime = formatRuntime(detail?.runtime) ?? formatClock(widget.item.durationMs);
    final progress = app.progressFor(_ref.key);
    final liked = app.isFavorite(_ref.key);
    final facts = [
      year,
      runtime,
      if (widget.item.name.toLowerCase().endsWith('.mkv')) 'MKV',
      if (_ref.accountLabel != null) _ref.accountLabel!,
      detail?.director,
      detail?.rating != null ? '★ ${detail!.rating!.toStringAsFixed(1)}' : null,
      ...?detail?.genres,
      formatBytes(widget.item.size ?? _ref.size),
    ].whereType<String>().where((fact) => fact.isNotEmpty).toList();
    final poster = detail?.posterUrl ?? _ref.posterUrl ?? widget.item.thumbLarge ?? widget.item.thumbMedium;
    final artwork = detail?.backdropUrl ?? _ref.backdropUrl ?? poster;
    final phone = R.isPhone(context);
    final pad = R.pagePad(context);

    final actions = <Widget>[
      if (progress != null) ...[
        TvButton(
          label: _busy
              ? 'กำลังเปิด…'
              : 'เล่นต่อ · ${formatWatchProgress(progress.positionMs, progress.durationMs)}',
          autofocus: true,
          expand: phone,
          icon: Icons.play_arrow_rounded,
          onPressed: _busy ? () {} : () => _play(title, resume: true),
        ),
        TvButton(
          label: 'เริ่มใหม่',
          filled: false,
          expand: phone,
          onPressed: _busy ? () {} : () => _play(title),
        ),
        TvButton(
          label: 'เล่นจบแล้ว',
          filled: false,
          expand: phone,
          icon: Icons.check_circle_outline,
          onPressed: () async {
            await app.markFinished(_ref.key);
            setState(() {});
          },
        ),
      ] else
        TvButton(
          label: _busy ? 'กำลังเปิด…' : 'เล่นเลย',
          autofocus: true,
          expand: phone,
          icon: Icons.play_arrow_rounded,
          onPressed: _busy ? () {} : () => _play(title),
        ),
      TvButton(
        label: liked ? 'เลิกFavourite' : 'Favourite',
        filled: liked,
        expand: phone,
        icon: liked ? Icons.favorite : Icons.favorite_border,
        onPressed: _toggleFavorite,
      ),
      TvButton(
        label: app.tr('editMatch'),
        filled: false,
        expand: phone,
        icon: Icons.edit_outlined,
        onPressed: _editMatch,
      ),
    ];

    Widget actionBlock() {
      if (!phone) {
        return Wrap(spacing: 12, runSpacing: 12, children: actions);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            actions[i],
          ],
        ],
      );
    }

    Widget metaLine() {
      return Text(
        facts.join('  ·  '),
        style: bodyStyle(size: phone ? 13 : 16, color: themeMuted),
      );
    }

    Widget copyColumn({required bool expand}) {
      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TvButton(
            label: 'กลับ',
            filled: false,
            onPressed: () => Navigator.of(context).pop(),
          ),
          if (expand) const Spacer() else SizedBox(height: phone ? 16 : 24),
          if (phone && poster != null) ...[
            Center(
              child: SizedBox(
                width: 168,
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: RemoteArt(url: poster, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text('Niceflix', style: brandStyle(size: phone ? 22 : 28, color: themeAccent)),
          SizedBox(height: phone ? 8 : 10),
          Text(title, style: displayStyle(size: phone ? 30 : 52)),
          SizedBox(height: phone ? 10 : 14),
          metaLine(),
          if (detail?.overview != null || _ref.overview != null) ...[
            SizedBox(height: phone ? 14 : 18),
            Text(
              detail?.overview ?? _ref.overview!,
              maxLines: phone ? 6 : 5,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(size: phone ? 15 : 19, color: const Color(0xFFD6D6DC)),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: bodyStyle(size: 16, color: themeDanger)),
          ],
          SizedBox(height: phone ? 20 : 28),
          actionBlock(),
          if (detail?.cast.isNotEmpty == true) ...[
            SizedBox(height: phone ? 20 : 28),
            Text('นักแสดง', style: bodyStyle(size: 16, weight: FontWeight.w700, color: themeMuted)),
            const SizedBox(height: 8),
            Text(
              detail!.cast.take(6).map((c) => c.name).join('   '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(size: phone ? 14 : 16),
            ),
          ],
          if (phone) const SizedBox(height: 24),
        ],
      );
      return expand ? column : column;
    }

    return PopScope(
      canPop: true,
      child: Scaffold(
      backgroundColor: themeBg,
      body: Stack(
            fit: StackFit.expand,
            children: [
              if (artwork != null)
                RemoteArt(url: artwork, fit: BoxFit.cover, alignment: Alignment.topCenter)
              else
                const ColoredBox(color: Color(0xFF101016)),
              if (!phone)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xF2050508), Color(0xCC050508), Color(0x66050508)],
                      stops: [0, 0.45, 1],
                    ),
                  ),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x99000000), Color(0xF2050508)],
                    stops: [0.2, 1],
                  ),
                ),
              ),
              SafeArea(
                child: phone
                    ? SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(pad, 12, pad, 28),
                        child: copyColumn(expand: false),
                      )
                    : Padding(
                        padding: EdgeInsets.fromLTRB(pad, 28, pad, 40),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(flex: 6, child: copyColumn(expand: true)),
                            if (poster != null) ...[
                              const SizedBox(width: 48),
                              Expanded(
                                flex: 3,
                                child: Align(
                                  alignment: Alignment.bottomRight,
                                  child: AspectRatio(
                                    aspectRatio: 2 / 3,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: RemoteArt(url: poster, fit: BoxFit.cover),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
      ),
    );
  }
}
