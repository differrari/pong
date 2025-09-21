ARCH       ?= aarch64-none-elf
CC         := $(ARCH)-gcc
CXX        := $(ARCH)-g++
LD         := $(ARCH)-ld

# Path to the [REDACTED] OS folder
OS_PATH ?= ../os
ENGINE_PATH ?= ../detour

# Executable name (Due to a filesystem bug, keep the name at max 5 characters and extension at 3)
EXEC_NAME ?= pong.elf

# Path to the system's libshared. Static link only for now
STDINC ?= $(OS_PATH)/shared/
STDLIB ?= $(OS_PATH)/shared/libshared.a
ENGINELIB ?= $(ENGINE_PATH)/detour.a
ENGINEINC ?= $(ENGINE_PATH)/
CFLAGS ?= -ffreestanding -nostdlib -std=c99 -I$(STDINC) -I$(ENGINEINC) -O0
FS_PATH ?= $(OS_PATH)/fs/redos/user/
FS_EXEC_PATH ?= $(FS_PATH)/$(EXEC_NAME)
C_SOURCE ?= $(shell find . -name '*.c')
OBJ ?= $(C_SOURCE:%.c=%.o)

.PHONY: dump

%.o : %.c
	$(CC) $(CFLAGS) -c -c $< -o $@

$(EXEC_NAME): $(OBJ)
	$(LD) -T linker.ld -o $(EXEC_NAME) $(OBJ) $(STDLIB) $(ENGINELIB)

all: $(EXEC_NAME)

run: all
	cp $(EXEC_NAME) $(FS_EXEC_PATH)
	(cd $(OS_PATH); ./createfs; ./run_virt)

clean: 	
	rm $(OBJ)
	rm $(EXEC_NAME)

dump: all
	$(ARCH)-objdump -S $(EXEC_NAME) > dump
