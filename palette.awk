# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Zerocracy
# SPDX-License-Identifier: MIT

# Read the palette's .name { color: #rgb } and .name { color: #rrggbb } rules.
BEGIN { RS = "}"; FS = "[{]" }
$1 ~ /\.[a-zA-Z0-9_-]+[[:space:]]*$/ && $2 ~ /^[[:space:]]*color[[:space:]]*:[[:space:]]*#[[:xdigit:]]+[[:space:]]*(;|$)/ {
  name = $1
  sub(/^.*\./, "", name)
  sub(/[[:space:]]+$/, "", name)
  hex = $2
  sub(/^[^#]*#/, "", hex)
  sub(/[^[:xdigit:]].*$/, "", hex)
  if (length(hex) == 3) {
    full = ""
    for (i = 1; i <= 3; i++) {
      digit = substr(hex, i, 1)
      full = full digit digit
    }
    hex = full
  }
  if (length(hex) == 6) {
    printf "\\definecolor{%s}{HTML}{%s}\n", name, hex
  }
}
