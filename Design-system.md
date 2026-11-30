# Niceflix Design System

Streaming dark UI for Android TV + mobile web. Brand first, touch-friendly on narrow screens, remote-friendly on TV.

## Brand

- **Name:** Niceflix (display as `NICEFLIX` in brand font)
- **Voice:** Clear, short labels. Thai primary; EN available in profiles.
- **Look:** Near-black canvas, Netflix-red accent, high-contrast white type. No purple gradients, no cream paper look, no card clutter in heroes.

## Color

| Token | Hex | Use |
|-------|-----|-----|
| `themeBg` | `#050508` | App canvas, browser `theme-color`, status bar, `html/body` |
| `themeRaised` | `#121218` | Elevated chips / icon wells |
| `themePanel` | `#18181F` | Panels, fields, account cards |
| `themeLine` | `#FFFFFF` @ 13% | Hairline borders |
| `themeText` | `#F5F5F7` | Primary text / icons |
| `themeMuted` | `#9A9AA3` | Secondary copy |
| `themeFaint` | `#6B6B74` | Tertiary / hints |
| `themeAccent` | `#E50914` | Brand + primary CTA |
| `themeAccentSoft` | `#FF4D57` | Soft accent text |
| `themeFocus` | `#FFFFFF` | Focus ring (TV / keyboard) |
| `themeDanger` | `#FF453A` | Destructive / errors |

## Typography

| Style | Font | Default size | Notes |
|-------|------|--------------|-------|
| Brand | Bebas Neue | 28–40 | Letter-spacing ~2.4, all-caps feel |
| Display | Outfit Bold | Phone 28 / TV 40–52 | Titles, screen headers |
| Body | Outfit | Phone 14–15 / TV 16–18 | UI copy |
| Meta | Outfit | 12–14 muted | Runtime, size, source |

Never break units across lines (keep `5.7 GB` together). Prefer `·` separators in one wrapping line of metadata.

## Spacing (4pt grid)

| Token | Phone | Compact | TV / wide |
|-------|-------|---------|-----------|
| Page pad | 16 | 28 | 48 |
| Section gap | 10–12 | 14 | 16–24 |
| Control height | 44 | 48 | 50 |
| Corner radius | 8–10 | 10 | 10–14 |
| Focus ring | 2–3px white | same | 3px |

## Breakpoints

Defined in `flutter/lib/layout/responsive.dart` (`R`):

- **Phone:** width `< 600` — stacked headers, full-width CTAs, poster above copy on detail
- **Compact:** width `< 900` — tighter pads, still mostly horizontal
- **Wide / TV:** ≥ 900 — rails, side-by-side detail, remote focus scale

## Components

### Buttons (`TvButton`)

- Height: `R.controlHeight` (44 phone / 50 TV)
- Primary: `themeAccent` fill, white label
- Secondary: white @ 20% fill
- Icon + label gap: 8–10
- On phone: prefer **full-width stacked** primary actions; icon-only for overflow toolbars
- Do not put 4+ labeled buttons in one non-wrapping `Row` on phone

### Page header (mobile)

Pattern for secondary screens (Profiles, Accounts):

1. Row 1: Back · Title · (optional icon actions)
2. Row 2: Secondary actions as a horizontal scroll **or** stacked full-width CTAs
3. Hint text below with muted body

Never squeeze Back + large title + two long labels into one overflowing row.

### Account card

- Panel background + 1px line (2px accent when active)
- Phone: info block on top, then **Wrap / column** of actions (`เปิดคลัง`, `โฟลเดอร์`, `เปลี่ยนชื่อ`, `ยกเลิกเชื่อม`)
- Wide: info left, actions right in a wrapping row

### Detail (movie)

- **Phone:** scrollable column — back → poster (centered, max width ~200) → brand → title → meta (single soft-wrap line) → overview → full-width buttons
- **Wide:** backdrop fill + left copy / right poster (existing TV layout)

### Focus

- TV: scale ~1.04–1.08 + white border when focused
- Phone / touch: lighter scale (~1.02); rely on tap targets ≥ 44px

## Motion

- Short transitions 140–200ms, ease-out
- Profile enter: fade + slight rise (~520ms)
- No decorative glow storms; motion supports hierarchy only

## Platform notes

| Surface | Auth | Playback | Layout |
|---------|------|----------|--------|
| Android TV APK | Device code | MKV via media_kit | Wide / landscape |
| Web desktop | Auth code + PKCE | Limited (no MKV) | Wide responsive |
| Web mobile | Auth code + PKCE | Limited | Phone stacked layouts |

### Artwork on mobile web

- Prefer Wikipedia / TMDB image CDNs (CORS OK). Wikidata API is skipped on web (no CORS).
- Do not send custom `User-Agent` from the browser (breaks CORS).
- `RemoteArt` uses `Image.network` on web; `CachedNetworkImage` on native.
- Detail phone layout shows poster centered above title when URL is available; OneDrive thumbs used as fallback when metadata has no poster.

## UI update log (mobile web fix)

- Fixed Profiles top bar overflow (actions scroll / compact icons)
- Fixed Accounts header overflow + account action row wrapping
- Fixed Detail phone layout (poster placement, meta wrap, full-width CTAs)
- Documented tokens above; implementation uses `theme.dart` + `layout/responsive.dart`
