#!/usr/bin/env bash
# Dipakai CI dan bisa dijalankan lokal: bash scripts/validate.sh [root]
set -euo pipefail

cd "${1:-.}"
SKILL_DIR=.claude/skills/elite-coding
SKILL="$SKILL_DIR/SKILL.md"
failed=0
fail() { echo "GAGAL: $1"; failed=1; }

[ -f AGENTS.md ] || { echo "GAGAL: AGENTS.md tidak ditemukan"; exit 1; }
[ -f "$SKILL" ] || { echo "GAGAL: SKILL.md tidak ditemukan"; exit 1; }
[ -f MUSE.md ] || fail "MUSE.md tidak ditemukan"

[ "$(head -n 1 "$SKILL")" = "---" ] || fail "frontmatter harus dimulai dengan ---"
grep -qx 'name: elite-coding' "$SKILL" || fail "name harus elite-coding"
grep -q '^description: ' "$SKILL" || fail "description tidak ada"

while read -r f; do
  [ -f "$SKILL_DIR/$f" ] || fail "referensi putus: $f"
done < <(grep -oE '`[A-Z]+\.md`' "$SKILL" | tr -d '`' | sort -u)

# File kepotong biasanya berakhir di dalam blok kode atau tepat di judul.
while IFS= read -r -d '' f; do
  result=$(awk '
    { line = $0; sub(/^ ? ? ?/, "", line) }
    fence == "" && line ~ /^(```|~~~)/ { fence = substr(line, 1, 3); start = NR; last = line; next }
    fence != "" {
      if (substr(line, 1, 3) == fence && line ~ /^(```+|~~~+)[ \t]*$/) fence = ""
      last = "code"; next
    }
    line ~ /[^ \t]/ { last = line }
    END {
      if (fence != "") print "blok kode tidak ditutup (mulai baris " start ")"
      else if (last ~ /^#+ /) print "berakhir di judul tanpa isi: " last
    }' "$f")
  [ -z "$result" ] || fail "$f: $result"
done < <(find . -path ./.git -prune -o -name '*.md' -type f -print0)

[ "$failed" -eq 0 ] || exit 1
echo "Semua pengecekan lulus"
