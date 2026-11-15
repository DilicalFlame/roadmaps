# Embedded hunter workspace Makefile
#
#   make BOARD=<name>          cross build playground.c for boards/<name>
#   make flash BOARD=<name>    build and flash it
#   make size BOARD=<name>     section sizes, plus the map file in build/
#   make Q=quests/d/x.c ...    same targets for an archived quest instead of the playground
#   make host                  build and run playground.c on the PC with -DHOST
#   make test                  build and run every tests/*.c on the PC against lib/
#   make OPT=1 ...             optimized (-Os) instead of debug (-Og)
#   make SAN=1 host|test       host builds with AddressSanitizer and UBSan
#   make clean
#
# lib/ is hardware free and builds for both the PC and the target.
# drivers/ and boards/ only build for the target.
# Put `BOARD = <name>` in a file named .board to stop typing it (it is ignored by git).

-include .board
BOARD   ?=
Q       ?= playground.c
NAME    := $(basename $(notdir $(Q)))
STD     ?= c17
WARN    := -Wall -Wextra -Wshadow -Wconversion -Wstrict-prototypes
CPPFLAGS += -Ilib/include -MMD -MP

ifeq ($(OPT),1)
  OPTFLAGS := -Os
  VARIANT  := rel
else
  OPTFLAGS := -Og
  VARIANT  := dbg
endif

.PHONY: all flash size host test clean need-board
.DEFAULT_GOAL := all

# --- host side ------------------------------------------------------------
HOST_CC    ?= cc
HOST_FLAGS := -std=$(STD) $(WARN) -g -O0 -DHOST
ifeq ($(SAN),1)
  HOST_FLAGS += -fsanitize=address,undefined -fno-omit-frame-pointer
  VARIANT := $(VARIANT)-san
endif
HBUILD  := build/host-$(VARIANT)
LIB_SRC := $(wildcard lib/src/*.c)
TESTS   := $(patsubst tests/%.c,$(HBUILD)/tests/%,$(wildcard tests/*.c))

host: $(HBUILD)/$(NAME)
	./$(HBUILD)/$(NAME) $(ARGS)

test: $(TESTS)
	@set -e; for t in $(TESTS); do echo "== $$t"; ./$$t; done; echo "all tests passed"

$(HBUILD)/$(NAME): $(Q) $(LIB_SRC)
	@mkdir -p $(@D)
	$(HOST_CC) $(CPPFLAGS) $(HOST_FLAGS) $^ -o $@ -lm

$(HBUILD)/tests/%: tests/%.c $(LIB_SRC)
	@mkdir -p $(@D)
	$(HOST_CC) $(CPPFLAGS) $(HOST_FLAGS) $^ -o $@ -lm

# --- target side ----------------------------------------------------------
# boards/<name>/board.mk must define:
#   CPU_FLAGS   for example -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard
#   LDSCRIPT    the linker script
#   BOARD_SRC   startup code and board init sources
#   FLASH_CMD   a command that flashes $(ELF), for example an openocd or probe-rs line
# and may add to CPPFLAGS (vendor headers) or LDFLAGS.
ifneq ($(BOARD),)
  include boards/$(BOARD)/board.mk
endif
CROSS   ?= arm-none-eabi-
TBUILD  := build/$(BOARD)-$(VARIANT)
ELF     := $(TBUILD)/$(NAME).elf
DRV_SRC := $(wildcard drivers/*.c)
TFLAGS   = -std=$(STD) $(WARN) -g3 $(OPTFLAGS) $(CPU_FLAGS) -ffunction-sections -fdata-sections -ffreestanding
TLDFLAGS = $(CPU_FLAGS) -T$(LDSCRIPT) -Wl,--gc-sections -Wl,-Map=$(TBUILD)/$(NAME).map --specs=nano.specs --specs=nosys.specs

need-board:
	@test -n "$(BOARD)" || { echo "set BOARD=<name>, one of: $$(ls boards | grep -v README)"; exit 2; }

all: need-board
	@$(MAKE) --no-print-directory $(ELF)
	@$(CROSS)size $(ELF)

$(ELF): $(Q) $(LIB_SRC) $(DRV_SRC) $(BOARD_SRC) $(LDSCRIPT)
	@mkdir -p $(@D)
	$(CROSS)gcc $(CPPFLAGS) -Iboards/$(BOARD) -Idrivers $(TFLAGS) $(filter %.c %.s %.S,$^) $(TLDFLAGS) $(LDFLAGS) -o $@
	$(CROSS)objcopy -O binary $@ $(@:.elf=.bin)

flash: all
	$(FLASH_CMD)

size: all
	@echo "map file: $(TBUILD)/$(NAME).map"

clean:
	rm -rf build

-include $(wildcard build/*/*.d build/*/*/*.d)
