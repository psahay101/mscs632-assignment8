% pitfalls.pl - four mistakes that are easy to make when writing these rules,
% each run against the real family facts so the effect is visible.
% Run:  swipl examples/pitfalls.pl
:- initialization(main, main).
:- ensure_loaded('../family').

% 1. No distinct/2: full siblings share two parents, so each answer repeats.
sibling_dup(X, Y) :- parent(P, X), parent(P, Y), X \= Y.

% 2. X \= Y tested first: S is still unbound, kevin unifies with it, and
%    \= fails before parent/2 can bind anything.
sibling_early(X, Y) :- X \= Y, parent(P, X), parent(P, Y).

% 3. Left recursion: the rule calls itself before parent/2 binds Z, so once
%    the real answers run out it recurses until the stack is exhausted.
ancestor_left(A, D) :- parent(A, D).
ancestor_left(A, D) :- ancestor_left(A, Z), parent(Z, D).

main :-
    findall(S, sibling_dup(kevin, S), Dups),
    format("1. without distinct/2:  sibling(kevin, S) gives ~w~n", [Dups]),
    findall(S, sibling(kevin, S), Fixed),
    format("   with distinct/2:     sibling(kevin, S) gives ~w~n~n", [Fixed]),

    findall(S, sibling_early(kevin, S), Early),
    format("2. X \\= Y first:        sibling(kevin, S) gives ~w~n~n", [Early]),

    set_prolog_flag(stack_limit, 50_000_000),
    catch(( findall(D, ancestor_left(arthur, D), L),
            format("3. left recursion: ~w~n", [L]) ),
          error(resource_error(R), _),
          format("3. left recursion:     ancestor(arthur, D) ran out of memory (~w)~n~n", [R])),

    (   setof(C, parent(noah, C), Cs)
    ->  format("4. setof/3: ~w~n", [Cs])
    ;   writeln("4. setof/3 with no answers fails instead of giving [];"),
        children_of(noah, None),
        format("   all_of/3 wraps it:   children_of(noah, C) gives ~w~n", [None])
    ).
