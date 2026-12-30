#!/usr/bin/env bash
# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Zerocracy
# SPDX-License-Identifier: MIT

set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$root/Makefile" "$work"
cd "$work"
mkdir bin
export PATH="$work/bin:$PATH"
cat > bin/latexmk <<'LATEXMK'
#!/usr/bin/env bash
set -euo pipefail
output=${!#}
output=${output%.tex}.pdf
if [[ ${FAIL_LATEX:-0} == 1 ]]; then
  printf "incomplete\n" > "$output"
  exit 12
fi
printf "complete\n" > "$output"
LATEXMK
chmod +x bin/latexmk
touch molot-regular.ttf .latexmkrc
touch brand-book.tex logo.svg palette.tex
if FAIL_LATEX=1 make --no-print-directory -o logo.svg -o palette.tex brand-book.pdf; then
  echo 'Expected the interrupted PDF build to fail' >&2
  exit 1
fi
make --no-print-directory -o logo.svg -o palette.tex brand-book.pdf
test "$(cat brand-book.pdf)" = complete
