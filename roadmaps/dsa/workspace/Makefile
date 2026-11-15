# DSA workspace Makefile
#
#   make test            build and run every ds/<name>/test_<name>.c
#   make test DS=heap    only one structure
#   make bench           build and run every ds/<name>/bench_<name>.c that exists
#   make algo A=dijkstra build and run algo/dijkstra.c (ARGS="..." to pass arguments)
#   make selftest        build and run the template itself
#   make SAN=1 ...       AddressSanitizer and UBSan
#   make OPT=1 ...       optimized (-O2), for benchmarks
#   make clean
#
# A structure built on others lists them, one name per line, in ds/<name>/deps
# (a stack on your dynamic array has a deps file containing "darray").

CC      ?= cc
WARN    := -Wall -Wextra -Wpedantic -Wshadow -Wstrict-prototypes
CFLAGS  ?= -std=c17 $(WARN) -g
LDLIBS  += -lm

ifeq ($(OPT),1)
  CFLAGS += -O2
  VARIANT := opt
else
  CFLAGS += -O0
  VARIANT := dbg
endif
ifeq ($(SAN),1)
  CFLAGS  += -fsanitize=address,undefined -fno-omit-frame-pointer
  LDFLAGS += -fsanitize=address,undefined
  VARIANT := $(VARIANT)-san
endif

BUILD      := build/$(VARIANT)
COMMON     := common/check.c common/bench.c
COMMON_H   := $(wildcard common/*.h)
ALL_DS     := $(filter-out _template,$(notdir $(wildcard ds/*)))
DS         ?= $(ALL_DS)

# sources and include flags of a structure plus its deps (list indirect deps too)
deps_of = $(1) $(shell cat ds/$(1)/deps 2>/dev/null)
srcs_of = $(foreach d,$(call deps_of,$(1)),ds/$(d)/$(d).c)
incs_of = $(foreach d,$(call deps_of,$(1)),-Ids/$(d))
hdrs_of = $(foreach d,$(call deps_of,$(1)),$(wildcard ds/$(d)/*.h))

define DS_RULES
$(BUILD)/test_$(1): ds/$(1)/test_$(1).c $(call srcs_of,$(1)) $(COMMON) $(COMMON_H) $(call hdrs_of,$(1))
	@mkdir -p $$(@D)
	$$(CC) $$(CFLAGS) -Icommon $(call incs_of,$(1)) ds/$(1)/test_$(1).c $(call srcs_of,$(1)) $(COMMON) $$(LDFLAGS) $$(LDLIBS) -o $$@
$(BUILD)/bench_$(1): ds/$(1)/bench_$(1).c $(call srcs_of,$(1)) $(COMMON) $(COMMON_H) $(call hdrs_of,$(1))
	@mkdir -p $$(@D)
	$$(CC) $$(CFLAGS) -Icommon $(call incs_of,$(1)) ds/$(1)/bench_$(1).c $(call srcs_of,$(1)) $(COMMON) $$(LDFLAGS) $$(LDLIBS) -o $$@
endef
$(foreach d,$(ALL_DS),$(eval $(call DS_RULES,$(d))))

TESTS   := $(foreach d,$(DS),$(BUILD)/test_$(d))
BENCHES := $(foreach d,$(DS),$(if $(wildcard ds/$(d)/bench_$(d).c),$(BUILD)/bench_$(d)))

.PHONY: test bench algo selftest clean
.DEFAULT_GOAL := test

test: $(TESTS)
	@set -e; for t in $(TESTS); do echo "== $$t"; ./$$t; done; echo "all structure tests passed"

bench: $(BENCHES)
	@set -e; for b in $(BENCHES); do ./$$b; done

# Algorithms include the structures they run on and link every structure.
ALL_DS_SRC := $(foreach d,$(ALL_DS),ds/$(d)/$(d).c)
ALL_DS_INC := $(foreach d,$(ALL_DS),-Ids/$(d))

algo:
	@test -n "$(A)" || { echo "usage: make algo A=<name> [ARGS=...]"; exit 2; }
	@mkdir -p $(BUILD)/algo
	$(CC) $(CFLAGS) -Icommon $(ALL_DS_INC) algo/$(A).c $(ALL_DS_SRC) $(COMMON) $(LDFLAGS) $(LDLIBS) -o $(BUILD)/algo/$(A)
	./$(BUILD)/algo/$(A) $(ARGS)

selftest:
	@mkdir -p $(BUILD)
	$(CC) $(CFLAGS) -Icommon -Ids/_template ds/_template/test_x.c ds/_template/x.c $(COMMON) $(LDFLAGS) $(LDLIBS) -o $(BUILD)/test_template
	./$(BUILD)/test_template

clean:
	rm -rf build
