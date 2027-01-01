<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Gerbil<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Gerbil is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Gerbil runs or compiles them).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The first version of Scheme+ for Gerbil , at the level of the version 23.0 of the other versions : the libraries of Scheme+
and the parser are translated from the Larceny version , with the same features : infix with operator precedence (Pratt
parser) , chained comparisons that evaluate a middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square
brackets and slices , def with return , overloading , the pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration
<code>(declare-literal op ...)</code> , the type annotation (ANNOTATION-ON) and the loops for , while and do ... while
translated with it into loops with arguments (the pragmas LOOPS-OFF / LOOPS-ON). The programs can also be written with the
sweet-expressions (SRFI 110).</p>
<p>The libraries of Scheme+ are modules of Gerbil (<code>:Scheme+</code> , <code>:Scheme+/...</code>) , compiled by gxc. A
program is run by gxi , or compiled in an executable that contains Scheme+ and does not need Gerbil to run.</p>

<h3>Requirements and build</h3>
<p><b>Gerbil 0.18 or later</b> (<a href="https://cons.io" target="_blank">Gerbil Scheme</a> , developed and tested with the
version 0.18.2 built from its sources , on x86-64 under <b>Linux</b>) and the C compiler that it uses , and nothing else : the
procedures of SRFI 25 (arrays) , match , and the forms of Racket and Guile that Scheme+ uses are in its libraries. In the
directory of Scheme+ for Gerbil :</p>
<pre>
make -j8
</pre>
<p>compiles the modules of Scheme+ , those of the parser (SRFI-105/) and the reader of SRFI 110 (SRFI-110/kernel.ss) in
.compiled/lib , then makes the two parsers (about 2 minutes with 8 jobs). Nothing is written in ~/.gerbil. When gxi is not in
the PATH , the directory of gxi and gxc is given the first time : <code>make GERBIL=/path/to/gerbil/bin</code> (it is kept in
the file .gerbil , used by the scripts , the tests and the examples).</p>

<h3>Converting , running and compiling a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4gerbil</b> , an executable , then run by gxi or compiled
(&lt;dir&gt; is the directory of Scheme+ for Gerbil) :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4gerbil program+.scm &gt; program.ss
&lt;dir&gt;/tools/run-program.sh program.ss
&lt;dir&gt;/tools/compile-program.sh program.ss          # makes program.exe
./program.exe
</pre>
<p>run-program.sh only gives to gxi the place of the compiled modules : <code>GERBIL_LOADPATH=&lt;dir&gt;/.compiled/lib gxi
program.ss</code> does the same. A small program is compiled in a few seconds , in an executable of about 15 Mb. The options of
the parser : <b>--verbose</b> , <b>--help</b>. The comments are not copied into the converted file. The parser gives the same
code as the parser of Racket (curly-infix2prefix4racket.rkt) , checked on the 46 programs of Scheme+ in curly infix of its
tests , and on their 21 programs with the type annotation , before its final pass for Gerbil :</p>
<ul>
<li>the imports of R7RS are written for a module of Gerbil : <code>(scheme base)</code> is <code>:scheme/base</code> ,
<code>(only (my lib) f)</code> is <code>(only-in :my/lib f)</code> , <code>(srfi 1)</code> is <code>:std/srfi/1</code> ,
<code>(srfi 27)</code> is the one of Gambit ; the import forms of Gerbil can also be written in the program ;</li>
<li>the names given again by (Scheme+) (define , if , do , when , unless ...) and the names that the program overloads are
excluded from the other imports (Gerbil keeps the first of two imports of a name , without a message) ;</li>
<li>an expression written before a definition in a body is written <code>(define scheme+-dummy-1 (begin expression
(void)))</code> , and the value of a definition that follows an effect is written <code>(##first-argument value
previous-definition)</code> : the C compiler of Gambit , used by gxc , can compute a definition of a body before the effects
written before it , and this keeps the order ;</li>
<li>a library (define-library , or library of R6RS) is written as a module of Gerbil (prelude: , package: , export ,
import) ;</li>
<li>a keyword written <code>#:key</code> , as in Racket , is written <code>key:</code> , the keyword of Gerbil.</li>
</ul>
<p>Example :</p>
<pre>
(import (scheme base) (scheme write) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>A library of the program</b> is converted as a program , in the file of its name (a library (my lib) in my/lib.ss , a
library (matrix) in matrix.ss) , and compiled from the directory of the program , where run-program.sh and compile-program.sh
find it :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4gerbil matrix+.scm &gt; matrix.ss
&lt;dir&gt;/tools/compile-library.sh matrix.ss            # in .compiled/lib of this directory
</pre>
<p>The <a href="examples/Makefile">Makefile of the examples</a> does it for the library of matrices of the neural network.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum ,
v[i] of a vector ... It writes the operations of Gerbil on flonums and fixnums (fl+ , fx+ ...) , <b>that check the types</b> ,
as in Racket : an exact 3 given for a flonum is an error. For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x) (fl+ 1. (fl* x (fl+ 2. (fl* x 3.)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>.</p>
<p>The times of the benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+
for Racket , <b>examples/benchmarks/run-benchmarks.sh</b>) , compiled by gxc , in ms (the median of 3 elapsed times , the mean
of two runs , on the performance cores) , without the annotation and with it (prefix source / infix source) :</p>
<table>
<tr><th></th><th>flonums</th><th>product of matrices</th><th>integers (Syracuse)</th><th>trapezoids</th></tr>
<tr><td>Scheme (without Scheme+)</td><td>516</td><td>937</td><td>388</td><td>211</td></tr>
<tr><td>Scheme+ without the annotation</td><td>536 / 459</td><td>972 / 1042</td><td>405 / 418</td><td>216 / 188</td></tr>
<tr><td>Scheme+ with the annotation</td><td>544 / 487</td><td>995 / 882</td><td>383 / 396</td><td>220 / 202</td></tr>
</table>
<p>All the versions give the same results. The times of two runs of the same program differ by up to 28 % : Scheme and Scheme+
run at about the same speed. As with Gambit in its safe mode , the annotation gains little : the compiler of Gambit already
writes the generic + , * ... with a direct path for the fixnums and the flonums.</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Gerbil : SRFI-110/kernel.ss) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4gerbil , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4gerbil program-sweet+.scm &gt; program.ss
</pre>
<p>Example :</p>
<pre>
import (scheme base) (scheme write) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the import.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of Gerbil. The
parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with
the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4gerbil.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS and of (Scheme+).</li>
<li>The overloaded operator gets its original from the import of the program , or from a module given by its name :
<code>(overload-operator * (scheme base) multiply-matrix-matrix (matrix? matrix?))</code>. The overloads are at the beginning of
the program or of the library , before any use of the operator. A library that overloads an operator exports it , and the
programs that use it exclude it from their other imports (see
<a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a> and the neural network).</li>
<li>The optional parameters are written <code>(x default)</code> and the keywords <code>#:key</code> , as in Racket :
<code>(define (area #:width (w 1) #:height (h 1)) {w * h})</code> , <code>(area #:width 3)</code>. A name that ends with a
colon is a symbol in Scheme+ (<code>+:</code> is an operator) : <code>width:</code> is not a keyword in a program converted by
the parser , write <code>#:width</code>.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) , that
the square brackets read , are given by (Scheme+). The format of Racket and Guile (~a ~s ~% ...) is in
<code>(import (only (Scheme+ gerbil-names) format))</code>.</li>
<li>The brackets <code>[ ]</code> are parentheses in Scheme+ , as in Racket (Gerbil reads <code>[1 2]</code> as a list).</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3 id="rules">Rules of Gerbil</h3>
<ul>
<li><b>A macro of the program written with syntax-case</b> imports the one of Scheme+ (as the one of Racket and of R6RS) for
the expansion :
<pre>
(import (scheme base) (scheme write) (Scheme+)
        (for-syntax (only-in :Scheme+/gerbil-syntax syntax syntax-case with-syntax)))

(define-syntax add2
  (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b)))))
</pre></li>
<li>A program run by gxi can use syntax objects at run time ; a compiled program can not , it does not contain the expander of
Gerbil.</li>
<li>gxi (0.18.2) refuses <code>define-values</code> and <code>let-values</code> with a dotted list of names (<code>(a . b)</code>) ,
that gxc compiles.</li>
<li>In a compiled program an operation whose value is not used , for example a vector-ref alone in a body , can be removed by
the compiler of Gambit , and its error with it.</li>
<li>When an error stops a program , it writes the message on stderr and ends with the exit code 70.</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> runs the tests of Scheme+ for Larceny translated for Gerbil (<b>tests/run-tests.sh</b>) by gxi , 770 checks :
769 pass and one is a known difference of Gerbil (tests/gerbil-differences.scm : the generic
<code>(log -0.0)</code> of Gerbil is -inf.0+&#960;i , the one of the annotation -inf.0 , as Racket for both) ; <b>make test-compiled</b> runs them compiled (8 checks
on syntax objects at run time are run only by gxi). Then the test suite of the sweet-expression reader of the
<a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/run-sweet-testsuite.ss , 455 tests :
in the strict SRFI 105 mode 453 pass , the two others are known differences of the read of Gerbil , that reads
<code>x:</code> in the expected result as a keyword ; in the mode of Scheme+ 446 pass , the 7 others are the curly brackets read
as infix with precedence , as in the other versions). The checks of rackunit are counted by the module of tests/rackunit.ss ,
each failed check is displayed with its expected and actual values.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a>) , or
by <b>make examples</b> in the directory of Scheme+ for Gerbil : the converted files and the executables are in
output_files_directory/. Each example is also run by gxi (make sssdyna-script ...).</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gerbil%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gerbil+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket , with the library
<a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and &#183; overloaded for the matrices , the square
brackets of the matrices overloaded in the library and used by the program) and the type annotation : the network is a
record built by a procedure with named arguments (<code>(make-ReseauRetroPropagation 'nc #(1 2 1) 'nbiter 5000
...)</code>) , its methods are procedures , with a fixed seed (the SRFI 27 of Gambit) : the results are the same at each run.
<b>make retro</b> (about 21 seconds : the network SINE learns in 20 s).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
