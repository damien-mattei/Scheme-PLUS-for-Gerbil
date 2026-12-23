;; gerbil-known-names.ss

;; The procedures and the macros of R7RS , of :Scheme+/gerbil-names and of :Scheme+/gerbil-compat , for known-program? of
;; :Scheme+/program-type. Written by a script , from the modules of Gerbil 0.18.2 : do not edit.
;;
;; This file is part of Scheme+

prelude: :gerbil/core
package: Scheme+

(export known-name-kind)

(import (only-in :Scheme+/gerbil-names make-eq-hashtable hashtable-set! hashtable-ref))

(define procedures
  '( * + - ->fl / < <= = > >= abs acos add1 and-map andmap angle any append append-map apply arithmetic-shift
    array-end array-rank array-ref array-set! array-start array? asin assoc assq assv atan binary-port?
    bitwise-and bitwise-arithmetic-shift bitwise-if bitwise-ior bitwise-not bitwise-xor boolean=? boolean?
    bound-identifier=? bytes? bytevector bytevector-append bytevector-copy bytevector-copy! bytevector-length
    bytevector-u8-ref bytevector-u8-set! bytevector? caaaar caaadr caaar caadar caaddr caadr caar cadaar
    cadadr cadar caddar cadddr caddr cadr call-with-current-continuation call-with-input-file
    call-with-output-file call-with-port call-with-string-output-port call-with-values call/cc car cdaaar
    cdaadr cdaar cdadar cdaddr cdadr cdar cddaar cddadr cddar cdddar cddddr cdddr cddr cdr ceiling
    char->integer char-alphabetic? char-ci<=? char-ci<? char-ci=? char-ci>=? char-ci>? char-downcase
    char-foldcase char-lower-case? char-numeric? char-ready? char-upcase char-upper-case? char-whitespace?
    char<=? char<? char=? char>=? char>? char? close-input-port close-output-port close-port command-line
    command-line-arguments complex? cons cons* cos current-error-port current-input-port current-jiffy
    current-output-port current-second datum->syntax delete-duplicates delete-file denominator digit-value
    display display-condition displayln drop dynamic-wind emergency-exit empty? environment eof-object
    eof-object? eprintf eq-hashtable-ref eq-hashtable-set! eq? equal-hash equal? eqv? error
    error-object-irritants error-object-message error-object? error? eval even? every exact exact->inexact
    exact-integer-sqrt exact-integer? exact? exception->string exists exit exn-message exn:fail? exp expt
    features fifth file-error? file-exists? filter find finite? first fixnum->flonum fixnum? fl* fl+ fl- fl/
    fl< fl<= fl= fl> fl>= flabs flacos flasin flatan flceiling flcos fldenominator fleven? flexp flexpt
    flfinite? flfloor flinfinite? flinteger? fllog flmax flmin flnan? flnegative? flnumerator flodd? flonum?
    floor floor-quotient floor-remainder floor/ flpositive? flround flsin flsqrt fltan fltruncate
    flush-output-port flzero? fold-right foldl for-all for-each force force-output format fourth fprintf
    free-identifier=? fx* fx+ fx- fx< fx<= fx= fx> fx>= fxabs fxand fxarithmetic-shift
    fxarithmetic-shift-left fxarithmetic-shift-right fxbit-count fxbit-set? fxeven? fxif fxior fxlength fxmax
    fxmin fxmodulo fxnegative? fxnot fxodd? fxpositive? fxquotient fxremainder fxxor fxzero? gcd
    generate-temporaries gensym? get-environment-variable get-environment-variables get-line
    get-output-bytevector get-output-string get-string-all get-string-n getenv hash-has-key? hash-keys
    hash-ref hash-set! hash-table->alist hash-table-count hash-table-delete! hash-table-exists?
    hash-table-keys hash-table-ref hash-table-ref/default hash-table-set! hash-table-update!
    hash-table-update!/default hash-table-values hash-table-walk hash-table? hash? hashq-ref hashq-set!
    hashtable-contains? hashtable-delete! hashtable-entries hashtable-keys hashtable-ref hashtable-set!
    hashtable-size hashtable-update! hashtable? identifier? imag-part inexact inexact->exact inexact?
    infinite? input-port-open? input-port? integer->char integer? interaction-environment iota
    jiffies-per-second keyword->string keyword? last last-pair lcm length list list* list->string
    list->u8vector list->vector list-copy list-head list-ref list-set! list-sort list-tail list? load log
    magnitude make-array make-bytevector make-eq-hashtable make-eqv-hashtable make-hash make-hash-table
    make-hashtable make-list make-parameter make-polar make-promise make-rectangular make-string make-vector
    make-weak-eq-hashtable make-weak-key-hash-table map map-in-order max member memp memq memv min modulo
    nan? negative? newline not null-environment null? number->string number? numerator odd?
    open-binary-input-file open-binary-output-file open-input-bytevector open-input-file open-input-string
    open-output-bytevector open-output-file open-output-nowhere open-output-string ormap output-port-open?
    output-port? pair? partition peek-char peek-u8 port-next-location port-text port? positive? pretty-print
    procedure-name procedure? promise? quotient raise raise-continuable raise-exception raise-read-eof-error
    raise-read-error raise-syntax-error rational? rationalize read read-bytevector read-bytevector! read-char
    read-error? read-line read-string read-u8 real-part real? register-port-text! remainder remove remq remv
    rest reverse round scheme-report-environment second set-car! set-cdr! shape sin span sqrt square string
    string->keyword string->list string->number string->symbol string->utf8 string->vector string-append
    string-ci<=? string-ci<? string-ci=? string-ci>=? string-ci>? string-contains string-contains-ci
    string-copy string-copy! string-downcase string-fill! string-foldcase string-for-each string-hash
    string-index string-length string-map string-null? string-prefix? string-ref string-set! string-suffix?
    string-upcase string<=? string<? string=? string>=? string>? string? sub1 substring symbol->string
    symbol-hash symbol=? symbol? syntax->datum syntax-e syntax-violation syntax? take take-while tan
    textual-port? third truncate truncate-quotient truncate-remainder truncate/ u8-list->bytevector u8-ready?
    utf8->string values vector vector->list vector->string vector-append vector-copy vector-copy!
    vector-fill! vector-for-each vector-length vector-map vector-ref vector-set! vector? void void?
    with-exception-handler with-input-from-file with-output-to-file with-output-to-string write
    write-bytevector write-char write-shared write-simple write-string write-u8 zero?))

(define macros
  '( ... => _ and begin case case-lambda cond cond-expand define define-record-type define-syntax
    define-syntax-rule define-values delay delay-force do else for/fold fx->fl guard identifier-syntax if
    include include-ci lambda let let* let*-values let-syntax let-values letrec letrec* letrec-syntax or
    parameterize quasiquote quasisyntax quote quote-syntax rec set! syntax syntax-case syntax-error
    syntax-rules unless unquote unquote-splicing unsyntax unsyntax-splicing when with-handlers with-syntax λ))

(define table
  (let ((h (make-eq-hashtable)))
    (for-each (lambda (n) (hashtable-set! h n 'procedure)) procedures)
    (for-each (lambda (n) (hashtable-set! h n 'macro)) macros)
    h))

;; procedure , macro or #f
(define (known-name-kind s) (hashtable-ref table s #f))
