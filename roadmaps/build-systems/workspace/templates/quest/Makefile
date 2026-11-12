# Quest @ID@: a correct starting point. Replace or grow it as the quest asks.
.DELETE_ON_ERROR:

CFLAGS ?= -O2 -g -Wall -Wextra
BUILD  := build/make
SRCS   := $(wildcard src/*.c)
OBJS   := $(SRCS:src/%.c=$(BUILD)/%.o)
APP    := $(BUILD)/app

.PHONY: all run clean

all: $(APP)

$(APP): $(OBJS)
	$(CC) $(LDFLAGS) -o $@ $^ $(LDLIBS)

$(BUILD)/%.o: src/%.c | $(BUILD)
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c -o $@ $<

$(BUILD):
	mkdir -p $@

run: $(APP)
	./$(APP)

clean:
	rm -rf $(BUILD)

-include $(OBJS:.o=.d)
