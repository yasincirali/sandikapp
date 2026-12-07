# en-GB (English, U.K.) — second keyword field for the Turkey storefront

Why (görünürlük turu, yasin "hepsini yap" 2026-12-07): the App Store Turkey
storefront indexes the English (U.K.) localization next to Turkish
(AppTweak/Phiture cross-localization test; we saw en-US indexed in TR on
2026-10-17). That gives a second 100-byte keyword field without touching the
TR/en-US fields. The words dropped on 2026-11-30 (mevduat, bes, birikim,
gümüş, çeyrek) go here, ASCII-spelled, plus words not in any other field.

- `keywords.txt` — 100 bytes, no word repeated from TR or en-US fields.
- `subtitle.txt` — 27/30 characters; only UK-store users see it.
- Name: same as en-US. Description / promotional text: copy `../en/`.

Check: `aso-olcum.yml` one week after the version carrying en-GB goes live;
the queries "mevduat takip", "bes takip", "birikim", "gümüş", "çeyrek" should
return to the first results. If they do not after two weekly runs, remove the
localization (no other field depends on it).
