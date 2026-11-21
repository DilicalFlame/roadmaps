# Build every quest in the lab: quests/<track>/<quest>/main.tex
# make                                    build everything that changed
# make Q=quests/tikz/first-tikz-picture   build one quest
# make check                              list warnings in every log
# make clean                              let latexmk remove generated files

LAB     := $(CURDIR)
export TEXINPUTS := $(LAB)/texmf//:
MAINS   := $(wildcard quests/*/*/main.tex)
Q       ?=
TARGETS := $(if $(Q),$(Q)/main.tex,$(MAINS))

.PHONY: all check clean

all:
	@for f in $(TARGETS); do \
	  d=$$(dirname $$f); echo "== $$d"; \
	  (cd $$d && latexmk -r $(LAB)/latexmkrc -silent main.tex) || exit 1; \
	done

check:
	@sh scripts/check-logs.sh quests

clean:
	@for f in $(TARGETS); do \
	  (cd $$(dirname $$f) && latexmk -r $(LAB)/latexmkrc -C -silent main.tex); \
	done
