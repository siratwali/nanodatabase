# ─── NanoDB Build System ─────────────────────────────────────────────────────
# CS-4002 Applied Programming | MS-CS-Spring-2026
# Works on Linux (GCC) and macOS (Apple Clang)

CXX      := g++
LDFLAGS  := -lm

# Base flags (work on both GCC and Clang)
CXXFLAGS := -std=c++17 -O2 -Wall -Wextra -Wpedantic \
            -Wno-unused-parameter -Wno-sign-compare \
            -I. -Iinclude

# GCC-only flags (Linux) — not supported by Apple Clang
UNAME := $(shell uname)
ifeq ($(UNAME), Linux)
CXXFLAGS += -Wno-format-truncation -Wno-stringop-truncation
endif

MAIN_SRC    := main.cpp
RUNNER_SRC  := test_runner.cpp
MAIN_BIN    := nanodb
RUNNER_BIN  := test_runner
DATA_DIR    := data

.PHONY: all clean run run_tests interactive dirs reset valgrind help

all: dirs $(MAIN_BIN) $(RUNNER_BIN)

dirs:
	@mkdir -p $(DATA_DIR) logs

$(MAIN_BIN): $(MAIN_SRC)
	$(CXX) $(CXXFLAGS) -o $@ $< $(LDFLAGS)
	@echo "Built: $(MAIN_BIN)"

$(RUNNER_BIN): $(RUNNER_SRC)
	$(CXX) $(CXXFLAGS) -o $@ $< $(LDFLAGS)
	@echo "Built: $(RUNNER_BIN)"

run: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) all

run_tests: $(RUNNER_BIN)
	./$(RUNNER_BIN) $(DATA_DIR) queries.txt

interactive: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) interactive

test_A: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) A

test_B: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) B

test_C: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) C

test_D: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) D

test_E: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) E

test_F: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) F

test_G: $(MAIN_BIN)
	./$(MAIN_BIN) $(DATA_DIR) G

valgrind: $(RUNNER_BIN)
	valgrind --leak-check=full --show-leak-kinds=all \
	         --track-origins=yes \
	         ./$(RUNNER_BIN) $(DATA_DIR) queries.txt

reset:
	@rm -rf $(DATA_DIR)/*.dat $(DATA_DIR)/*.meta $(DATA_DIR)/catalog.txt
	@echo "Data files removed. Re-run to regenerate."

clean:
	@rm -f $(MAIN_BIN) $(RUNNER_BIN) nanodb_execution.log
	@echo "Cleaned."

clean_all: clean reset

help:
	@echo "NanoDB Build Targets:"
	@echo "  make all          — Build nanodb and test_runner"
	@echo "  make run          — Run all test cases (A-G)"
	@echo "  make run_tests    — Run automated workload (queries.txt)"
	@echo "  make interactive  — Start interactive SQL shell"
	@echo "  make test_A..G    — Run individual test case"
	@echo "  make reset        — Delete generated data files"
	@echo "  make clean        — Remove binaries and logs"
