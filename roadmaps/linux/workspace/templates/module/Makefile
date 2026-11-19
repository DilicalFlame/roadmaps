# Builds against KSRC (your kernel tree, passed by ./q) or the running kernel's headers.
KDIR ?= $(if $(wildcard $(KSRC)/Makefile),$(KSRC),/lib/modules/$(shell uname -r)/build)

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) modules
clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) clean
.PHONY: all clean
