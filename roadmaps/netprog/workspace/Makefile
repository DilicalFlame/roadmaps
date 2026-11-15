# Build and test every project that has a Makefile, then run the lab scenarios.
# Each project folder owns its own build; this file only walks them.

PROJECTS := $(patsubst %/Makefile,%,$(wildcard projects/*/Makefile))
SCENARIOS := $(wildcard lab/scenarios/*.toml)
NETLAB ?= lab/netlab

.PHONY: all test scenarios clean $(PROJECTS)

all: $(PROJECTS)

$(PROJECTS):
	$(MAKE) -C $@

test: all
	@for p in $(PROJECTS); do $(MAKE) -C $$p test || exit 1; done

# Needs root and your netlab tool (D-Rank: Topology Files, C-Rank: Scenario Runner).
scenarios:
	@for s in $(SCENARIOS); do echo "== $$s"; sudo $(NETLAB) run $$s || exit 1; done

clean:
	@for p in $(PROJECTS); do $(MAKE) -C $$p clean; done
	rm -rf lab/runs
