# Hunter workspace Makefile
#
#   make              build and run playground.c       (ARGS="..." to pass arguments)
#   make run Q=path   build and run one archived quest (for example Q=quests/e/awakening.c)
#   make test         build and run every tests/*.c against lib/
#   make lib          build lib/ into a static library
#   make SAN=1 ...    same, with AddressSanitizer and UBSan
#   make OPT=1 ...    same, optimized (-O2) instead of debug
#   make clean
#
# Everything links against lib/, your own growing standard library.

CC      ?= cc
STD     ?= c17
WARN    := -Wall -Wextra -Wpedantic -Wshadow -Wstrict-prototypes
CFLAGS  ?= -std=$(STD) $(WARN) -g
CPPFLAGS += -Ilib/include -MMD -MP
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

# Each flag combination gets its own build folder, so switching never mixes objects.
BUILD   := build/$(VARIANT)
LIB_SRC := $(wildcard lib/src/*.c)
LIB_OBJ := $(LIB_SRC:lib/src/%.c=$(BUILD)/lib/%.o)
LIB     := $(if $(LIB_SRC),$(BUILD)/libhunter.a)
TESTS   := $(patsubst tests/%.c,$(BUILD)/tests/%,$(wildcard tests/*.c))

.PHONY: play run test lib clean
.DEFAULT_GOAL := play

play: $(BUILD)/playground
	./$(BUILD)/playground $(ARGS)

run:
	@test -n "$(Q)" || { echo "usage: make run Q=quests/<rank>/<id>.c [ARGS=...]"; exit 2; }
	@$(MAKE) --no-print-directory $(BUILD)/quests/$(basename $(notdir $(Q)))-bin SRC=$(Q)
	./$(BUILD)/quests/$(basename $(notdir $(Q)))-bin $(ARGS)

test: $(TESTS)
	@set -e; for t in $(TESTS); do echo "== $$t"; ./$$t; done; echo "all tests passed"

lib: $(LIB)

$(BUILD)/playground: playground.c $(LIB)
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(LIB) $(LDFLAGS) $(LDLIBS) -o $@

$(BUILD)/quests/%-bin: $(SRC) $(LIB)
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(SRC) $(LIB) $(LDFLAGS) $(LDLIBS) -o $@

$(BUILD)/tests/%: tests/%.c $(LIB)
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(LIB) $(LDFLAGS) $(LDLIBS) -o $@

$(BUILD)/lib/%.o: lib/src/%.c
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD)/libhunter.a: $(LIB_OBJ)
	$(AR) rcs $@ $^

playground.c:
	cp templates/playground.c $@

clean:
	rm -rf build

-include $(wildcard $(BUILD)/*.d $(BUILD)/*/*.d)
