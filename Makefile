# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Zerocracy
# SPDX-License-Identifier: MIT

.SHELLFLAGS=-e -o pipefail -c
.DELETE_ON_ERROR:
.ONESHELL:
SHELL=bash
.PHONY: all test test-download test-assets test-depends test-clean clean FORCE

all: brand-book.pdf

test: test-download test-assets test-depends test-clean brand-book.pdf
	texsc brand-book.tex
	texqc brand-book

test-assets:
	bash test-assets.sh
	bash test-pdf-retry.sh

test-depends:
	bash test-depends.sh

test-download:
	bash test-font-download.sh Makefile

test-clean:
	bash test-clean.sh

molot-regular.ttf:
	tmp=$$(mktemp "$@.XXXXXX")
	trap 'rm -f "$$tmp"' EXIT
	wget -O "$$tmp" https://www.yegor256.com/fonts/molot/$@
	if ! test -s "$$tmp"; then
		echo "Downloaded font $@ is empty" >&2
		exit 1
	fi
	mv "$$tmp" "$@"

logo.svg: FORCE
	temp=$$(mktemp "$@.XXXXXX")
	trap 'rm -f "$${temp}"' EXIT
	wget --quiet -O "$${temp}" https://www.zerocracy.com/svg/logo.svg
	if ! cmp -s "$${temp}" "$@"; then
		mv "$${temp}" "$@"
	fi

palette.css: FORCE
	temp=$$(mktemp "$@.XXXXXX")
	trap 'rm -f "$${temp}"' EXIT
	wget --quiet -O "$${temp}" https://www.zerocracy.com/css/palette.css
	if ! cmp -s "$${temp}" "$@"; then
		mv "$${temp}" "$@"
	fi

palette.tex: palette.css Makefile
	temp=$$(mktemp "$@.XXXXXX")
	trap 'rm -f "$${temp}"' EXIT
	grep -oE '\.[a-zA-Z0-9_-]+\{color:.[0-9a-fA-F]+' < "$<" | sed -E 's/\.([a-zA-Z0-9_-]+)\{color:.([0-9a-fA-F]+)/\\definecolor{\1}{HTML}{\2}/' > "$${temp}"
	if ! cmp -s "$${temp}" "$@"; then
		mv "$${temp}" "$@"
	fi

brand-book.pdf: brand-book.tex molot-regular.ttf .latexmkrc logo.svg palette.tex
	latexmk -pdf -latexoption=-interaction=nonstopmode -latexoption=-halt-on-error $<

FORCE:

clean:
	rm -f -- brand-book.{aux,bbl,bcf,blg,dvi,fdb_latexmk,fls,log,out,pdf,run.xml,synctex.gz,xcp}
	rm -f -- brand-book-blx.bib iexec.ret logo.svg palette.css palette.tex molot-regular.ttf
	if [[ ! -L svg-inkscape ]]; then rm -f -- svg-inkscape/logo_svg-{tex.pdf,tex.pdf_tex,raw.pdf}; fi
