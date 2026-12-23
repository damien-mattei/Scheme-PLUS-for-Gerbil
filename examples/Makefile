# Makefile of the examples of Scheme+ for Gerbil
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ (the files *-sweet+.scm ,
#        written in sweet-expressions (SRFI 110) , with sweet-infix2prefix4gerbil , the other ones with
#        curly-infix2prefix4gerbil) : the programs in <name>+.ss , the library (matrix-by-vectors) of
#        matrix-by-vectors+.scm in matrix-by-vectors.ss ; then compiles the library and the programs (<name>+.exe)
# make sssdyna        : runs the compiled program SssDyna (the subset sum problem)
# make sssdyna-script : runs the converted program with gxi (the program is interpreted , Scheme+ is compiled)
# make sweet          : runs the compiled program example-sweet (written in sweet-expressions , SRFI 110)
# make sweet-script   : runs the converted program with gxi
# make retro          : runs the compiled program of the back propagation v3 (by vectors , translated from Scheme+ for
#                       Racket , the library of matrices (matrix-by-vectors) , a record , a fixed seed) : the networks
#                       NOT , XOR and SINE (SINE : 50000 iterations of a network 1-70-70-1)
# make retro-script   : runs the converted program with gxi
# Scheme+ for Gerbil is in the directory SCHEME_PLUS_FOR_GERBIL (make there first) :
#   make SCHEME_PLUS_FOR_GERBIL=/path/to/Scheme+/for/Gerbil
# The benchmarks are in benchmarks/ (benchmarks/run-benchmarks.sh).

SHELL := /bin/bash

# the directory of Scheme+ for Gerbil
SCHEME_PLUS_FOR_GERBIL = ..
SP := $(abspath $(SCHEME_PLUS_FOR_GERBIL))

PARSER = $(SP)/curly-infix2prefix4gerbil
SWEET_PARSER = $(SP)/sweet-infix2prefix4gerbil
RUN = $(SP)/tools/run-program.sh

# sub directory where the converted files and the compiled programs are written
MD = output_files_directory

# the programs (the other Scheme+ file of the directory is a library)
RETRO = exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gerbil+
PROGRAMS = SssDyna+ example-sweet+ $(RETRO)
LIBRARY = $(MD)/.compiled/lib/matrix-by-vectors.ssi

all: $(addprefix $(MD)/,$(addsuffix .exe,$(PROGRAMS)))

$(MD):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

# the converted files are kept
.PRECIOUS: $(MD)/%.ss

# the library of the matrices : (matrix-by-vectors) in the file of its name
$(MD)/matrix-by-vectors.ss: matrix-by-vectors+.scm $(PARSER) | $(MD)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

$(LIBRARY): $(MD)/matrix-by-vectors.ss
	@echo COMPILING $< :
	cd $(MD) && $(SP)/tools/compile-library.sh matrix-by-vectors.ss
	@touch $@

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(MD)/%-sweet+.ss: %-sweet+.scm $(SWEET_PARSER) | $(MD)
	@echo CONVERTING $< :
	$(SWEET_PARSER) $< > $@

$(MD)/%+.ss: %+.scm $(PARSER) | $(MD)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

# a program
$(MD)/%.exe: $(MD)/%.ss $(LIBRARY)
	@echo COMPILING $< :
	$(SP)/tools/compile-program.sh $< $@

sssdyna: $(MD)/SssDyna+.exe
	$<

sssdyna-script: $(MD)/SssDyna+.ss
	$(RUN) $<

sweet: $(MD)/example-sweet+.exe
	$<

sweet-script: $(MD)/example-sweet+.ss
	$(RUN) $<

retro: $(MD)/$(RETRO).exe
	$<

retro-script: $(MD)/$(RETRO).ss $(LIBRARY)
	$(RUN) $<

.PHONY: all sssdyna sssdyna-script sweet sweet-script retro retro-script
