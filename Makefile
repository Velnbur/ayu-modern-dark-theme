# Development tasks for ayu-modern-dark-theme.
#
#   make            lint, compile and test (what CI runs)
#   make test       run the ERT suite
#   make preview    open a clean Emacs with the theme from this checkout
#
# EMACS can be overridden, e.g. `make EMACS=emacs-29.1 test'.

EMACS ?= emacs
BATCH  = $(EMACS) -Q --batch -L .

THEME  = ayu-modern-dark-theme.el
TESTS  = $(wildcard test/*-test.el)
EL     = $(THEME) $(TESTS) $(wildcard scripts/*.el)

.PHONY: all ci lint checkdoc package-lint indent-check indent compile test \
        preview clean distclean help

all: ci

ci: lint compile test

help:
	@sed -n 's/^#   //p' Makefile

lint: package-lint indent-check

package-lint:
	$(BATCH) -l scripts/deps.el -l scripts/lint.el $(THEME)

indent-check:
	$(BATCH) -l scripts/check-indent.el $(EL)

indent:
	FIX=1 $(BATCH) -l scripts/check-indent.el $(EL)

compile:
	$(BATCH) --eval "(setq byte-compile-error-on-warn t)" \
	  -f batch-byte-compile $(THEME) $(TESTS)

test:
	$(BATCH) -L test $(addprefix -l ,$(TESTS)) -f ert-run-tests-batch-and-exit

preview:
	$(EMACS) -Q -l scripts/preview.el

clean:
	rm -f *.elc test/*.elc scripts/*.elc

distclean: clean
	rm -rf .deps
