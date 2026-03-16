EMACS ?= emacs

.PHONY: test
test:
	$(EMACS) -Q --batch \
		-L . \
		-l tests/code-anchor-test.el \
		-f ert-run-tests-batch-and-exit
