#!/usr/bin/env bash
# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Zerocracy
# SPDX-License-Identifier: MIT

set -euo pipefail
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

awk -f palette.awk > "$scratch/actual.tex" <<'CSS'
.red{color:#ba1200}.short{color:#3aF}.named{color:red}
.soft-blue {
  color: #00aaFF; padding: 0;
}
.alpha{color:#11223344}.bad{color:#abcXYZ}.empty{color:#}
CSS
cat > "$scratch/expected.tex" <<'TEX'
\definecolor{red}{HTML}{ba1200}
\definecolor{short}{HTML}{33aaFF}
\definecolor{soft-blue}{HTML}{00aaFF}
TEX
diff -u "$scratch/expected.tex" "$scratch/actual.tex"
