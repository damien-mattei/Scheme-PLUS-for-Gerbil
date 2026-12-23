# Scheme+ for Gerbil
#
# make       : compiles the modules of Scheme+ (Scheme+/*.ss and the root Scheme+.ss , the module :Scheme+) and of its
#              parsers (SRFI-105/*.ss , SRFI-110/kernel.ss) , in .compiled/lib , then makes the two parsers , executables ;
#              make -j8 compiles several modules at once
#
# make test  : the tests (tests/run-tests.sh) : each test converted , then run by gxi ; then the test suite of the
#              sweet-expression reader ; the known differences of Gerbil are counted apart (tests/gerbil-differences.scm)
# make test-compiled : the same , each test compiled by gxc and run
# make examples : converts and compiles the examples (examples/Makefile)
#
# A program in Scheme+ (curly infix) is converted by the parser (SRFI 105) :
#   ./curly-infix2prefix4gerbil program+.scm > program.ss
# and a program in sweet-expressions (SRFI 110) by ./sweet-infix2prefix4gerbil program-sweet+.scm > program.ss
# The converted program , in prefix Scheme+ , is run by gxi , or compiled in an executable :
#   tools/run-program.sh program.ss
#   tools/compile-program.sh program.ss ; ./program.exe
#
# GERBIL is the directory of the programs gxi and gxc of Gerbil , version 0.18 or later (make GERBIL=/path/to/gerbil/bin) :
# by default the one of the previous make (written in .gerbil , where the scripts find it) , else the one of the PATH

GERBIL ?= $(or $(shell cat .gerbil 2>/dev/null),$(shell dirname "$$(command -v gxi)" 2>/dev/null))
export GERBIL_PATH = $(CURDIR)/.compiled
export GERBIL_LOADPATH = $(CURDIR)/.compiled/lib

MODULES = $(sort $(wildcard Scheme+/*.ss)) Scheme+.ss $(sort $(wildcard SRFI-105/*.ss)) SRFI-110/kernel.ss tests/rackunit.ss
COMPILED = $(patsubst %.ss,.compiled/lib/%.ssi,$(MODULES))

PARSERS = curly-infix2prefix4gerbil sweet-infix2prefix4gerbil

all: $(PARSERS)

# the version of Gerbil is checked , and its directory written in .gerbil , only when it changes
.gerbil: FORCE
	@tools/find-gerbil.sh "$(GERBIL)"

FORCE:

.compiled/deps.mk: $(MODULES) tools/deps.sh
	@mkdir -p .compiled/lib
	@tools/deps.sh $(MODULES) > $@

-include .compiled/deps.mk

$(COMPILED): .compiled/lib/%.ssi: %.ss .gerbil
	@echo "gxc $<"
	@tools/compile-module.sh $(GERBIL)/gxc $<
	@touch $@

# the parsers : executables
curly-infix2prefix4gerbil: curly-infix2prefix4gerbil.ss $(COMPILED)
	@echo "gxc -exe $<"
	@tools/compile-executable.sh $< $@

# after the other parser : they share the object files of the modules
sweet-infix2prefix4gerbil: sweet-infix2prefix4gerbil.ss $(COMPILED) | curly-infix2prefix4gerbil
	@echo "gxc -exe $<"
	@tools/compile-executable.sh $< $@

test: all
	tests/run-tests.sh

test-compiled: all
	tests/run-tests.sh --compiled

examples: all
	$(MAKE) -C examples

.PHONY: FORCE all test test-compiled examples
