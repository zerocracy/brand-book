# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Zerocracy
# SPDX-License-Identifier: MIT

.SHELLFLAGS=-e -o pipefail -c
.ONESHELL:
SHELL=bash
.PHONY: all test test-download test-clean clean

all: brand-book.pdf

test: test-download test-clean brand-book.pdf
	texsc brand-book.tex
	texqc brand-book

test-download:
	bash test-font-download.sh Makefile

test-clean:
	bash test-clean.sh

molot-regular.ttf:
	tmp=$$(mktemp "$@.XXXXXX")
	trap 'rm -f "$$tmp"' EXIT
	wget -O "$$tmp" https://www.yegor256.com/fonts/molot/$@
	mv "$$tmp" "$@"

brand-book.pdf: brand-book.tex molot-regular.ttf .latexmkrc
	latexmk -pdf -latexoption=-interaction=nonstopmode -latexoption=-halt-on-error $<

clean:
	rm -f -- brand-book.{aux,bbl,bcf,blg,dvi,fdb_latexmk,fls,log,out,pdf,run.xml,synctex.gz,xcp}
	rm -f -- brand-book-blx.bib iexec.ret logo.svg palette.css palette.tex molot-regular.ttf
	if [[ ! -L svg-inkscape ]]; then rm -f -- svg-inkscape/logo_svg-{tex.pdf,tex.pdf_tex,raw.pdf}; fi
