#!/usr/bin/env bash
# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Zerocracy
# SPDX-License-Identifier: MIT
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
cp "$root/Makefile" "$root/.gitignore" "$scratch/"
cd "$scratch"
git init -q
mkdir .idea svg-inkscape
printf '%s\n' 'personal settings' > .idea/workspace.xml
printf '%s\n' 'local archive' > draft.zip
printf '%s\n' 'local typeface' > draft.ttf
touch brand-book.pdf brand-book.log brand-book.aux logo.svg palette.css palette.tex
touch molot-regular.ttf svg-inkscape/logo_svg-tex.pdf svg-inkscape/logo_svg-tex.pdf_tex
make --no-print-directory clean
test "$(cat .idea/workspace.xml)" = 'personal settings'
test "$(cat draft.zip)" = 'local archive'
test "$(cat draft.ttf)" = 'local typeface'
for file in brand-book.pdf brand-book.log brand-book.aux logo.svg palette.css palette.tex \
    molot-regular.ttf svg-inkscape/logo_svg-tex.pdf svg-inkscape/logo_svg-tex.pdf_tex; do
    test ! -e "$file"
done
make --no-print-directory clean
rmdir svg-inkscape
mkdir shared
touch shared/logo_svg-tex.pdf
ln -s shared svg-inkscape
make --no-print-directory clean
test -f shared/logo_svg-tex.pdf
echo 'Only the generated brand book files were removed'
