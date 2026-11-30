#!/usr/bin/env bash
# Koşul motoru paketini üretir: Dart → JS, başına kaynak özeti (test bayatlığı yakalar).
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/../.."
cikti=supabase/functions/_shared/kosul_motoru.js
ozet=$(cat lib/services/kosul_motoru.dart lib/services/gosterge_betigi/*.dart tool/kosul_motoru/main.dart | sha256sum | cut -c1-16)
gecici=$(mktemp -d)
dart compile js -O2 --no-source-maps -o "$gecici/k.js" tool/kosul_motoru/main.dart >/dev/null
{
  echo "// @ts-nocheck"
  echo "// kaynak-ozeti: $ozet"
  echo "// ÜRETİLDİ — elle düzenleme. Kaynak lib/services/kosul_motoru.dart; bash tool/kosul_motoru/derle.sh"
  cat "$gecici/k.js"; echo
  echo "export const kosulOlc = (girdi) => globalThis.sandikKosul(girdi);"
} > "$cikti"
rm -rf "$gecici"
echo "$cikti ($ozet)"
