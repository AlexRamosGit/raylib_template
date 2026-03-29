# ============================================================
#  Raylib Template - Makefile
#  Supports: Windows (MinGW), macOS
# ============================================================
 
# --- Project Settings ---------------------------------------
TARGET  := game
SRC_DIR := src
INC_DIR := include
LIB_DIR := lib
BIN_DIR := bin
 
# Auto-collect all .c files in src/ (add subdirs below if needed)
SRCS := $(wildcard $(SRC_DIR)/*.c)
OBJS := $(patsubst $(SRC_DIR)/%.c, $(BIN_DIR)/%.o, $(SRCS))
 
# --- Compiler & Base Flags ----------------------------------
CC      := gcc
CFLAGS  := -Wall -Wextra -I$(INC_DIR)
LDFLAGS := -L$(LIB_DIR) -lraylib
 
# --- Platform Detection -------------------------------------
ifeq ($(OS), Windows_NT)
    # Windows (MinGW)
    PLATFORM  := Windows
    TARGET    := $(BIN_DIR)/$(TARGET).exe
    LDFLAGS   += -lopengl32 -lgdi32 -lwinmm -lcomdlg32 -lole32
    # Suppress the console window for release builds (comment out if you want the terminal)
    # LDFLAGS += -mwindows
else
    UNAME := $(shell uname -s)
    ifeq ($(UNAME), Darwin)
        # macOS
        PLATFORM  := macOS
        TARGET    := $(BIN_DIR)/$(TARGET)
        LDFLAGS   += -framework OpenGL -framework Cocoa \
                     -framework IOKit -framework CoreFoundation \
                     -framework CoreVideo
    else
        # Linux (bonus - easy to add)
        PLATFORM  := Linux
        TARGET    := $(BIN_DIR)/$(TARGET)
        LDFLAGS   += -lGL -lm -lpthread -ldl -lrt -lX11
    endif
endif
 
# --- Build Modes --------------------------------------------
# Usage: make          (debug)
#        make release  (optimized)
DEBUG_FLAGS   := -g -O0 -DDEBUG
RELEASE_FLAGS := -O2 -DNDEBUG
 
ifeq ($(BUILD), release)
    CFLAGS += $(RELEASE_FLAGS)
else
    CFLAGS += $(DEBUG_FLAGS)
endif
 
# --- Targets ------------------------------------------------
.PHONY: all release clean rebuild run info
 
all: info $(BIN_DIR) $(TARGET)
	@echo Done! Binary: $(TARGET)
 
release:
	$(MAKE) BUILD=release all
 
# Link
$(TARGET): $(OBJS)
	$(CC) $(OBJS) -o $@ $(LDFLAGS)
 
# Compile each .c -> .o
$(BIN_DIR)/%.o: $(SRC_DIR)/%.c | $(BIN_DIR)
	$(CC) $(CFLAGS) -c $< -o $@
 
# Create bin/ if it doesn't exist
$(BIN_DIR):
	mkdir -p $(BIN_DIR)
 
clean:
	rm -rf $(BIN_DIR)
 
rebuild: clean all
 
run: all
	$(TARGET)
 
info:
	@echo Platform : $(PLATFORM)
	@echo Sources  : $(SRCS)
	@echo Build    : $(if $(filter release,$(BUILD)),Release,Debug)
 
