% family.pl - a four-generation family tree in Prolog.
% MSCS-632 Assignment 8: facts for parent, male and female; rules for the
% derived relationships; recursive rules for ancestors and descendants.
%
% Load:  swipl family.pl
% Try:   ?- parent(robert, Child).        ?- siblings_of(sarah, S).
%        ?- cousin(kevin, ryan).           ?- descendants_of(arthur, D).
%        ?- relationship(noah, arthur, R). ?- print_tree(arthur).
%
% The family is fictional. Paul has a son, Daniel, from an earlier
% relationship, so the tree also contains half-siblings.

% ============================================================== facts ==

% parent(Parent, Child)
% generation 1 -> 2
parent(arthur, robert).    parent(margaret, robert).
parent(arthur, linda).     parent(margaret, linda).
parent(arthur, james).     parent(margaret, james).
parent(walter, susan).     parent(helen, susan).
parent(walter, david).     parent(helen, david).
% generation 2 -> 3
parent(robert, kevin).     parent(susan, kevin).
parent(robert, emily).     parent(susan, emily).
parent(robert, jason).     parent(susan, jason).
parent(linda, sarah).      parent(paul, sarah).
parent(linda, michael).    parent(paul, michael).
parent(rachel, daniel).    parent(paul, daniel).
parent(james, olivia).     parent(karen, olivia).
parent(david, ryan).       parent(nancy, ryan).
parent(david, chloe).      parent(nancy, chloe).
% generation 3 -> 4
parent(kevin, noah).       parent(amy, noah).
parent(kevin, mia).        parent(amy, mia).
parent(sarah, lucas).      parent(tom, lucas).
parent(olivia, ava).       parent(ethan, ava).
parent(ryan, leo).         parent(grace, leo).

male(arthur).  male(walter).  male(robert).  male(james).   male(david).
male(paul).    male(kevin).   male(jason).   male(michael). male(daniel).
male(ryan).    male(tom).     male(ethan).   male(noah).    male(lucas).
male(leo).

female(margaret). female(helen).  female(susan).  female(linda).
female(rachel).   female(karen).  female(nancy).  female(emily).
female(sarah).    female(olivia). female(chloe).  female(amy).
female(grace).    female(mia).    female(ava).

% ======================================================= simple rules ==

person(P) :- male(P).
person(P) :- female(P).

child(C, P)    :- parent(P, C).
father(F, C)   :- parent(F, C), male(F).
mother(M, C)   :- parent(M, C), female(M).
son(S, P)      :- parent(P, S), male(S).
daughter(D, P) :- parent(P, D), female(D).

% sibling(X, Y): X and Y share at least one parent. Full siblings share
% two parents, so the body succeeds twice per pair; distinct/2 keeps one
% answer. X \= Y must come after parent/2 has bound both variables.
sibling(X, Y) :-
    distinct(X-Y, (parent(P, X), parent(P, Y), X \= Y)).

% full_sibling(X, Y): siblings with no parent of X missing from Y.
full_sibling(X, Y) :-
    sibling(X, Y),
    \+ (parent(P, X), \+ parent(P, Y)).

half_sibling(X, Y) :- sibling(X, Y), \+ full_sibling(X, Y).

brother(B, X) :- sibling(B, X), male(B).
sister(S, X)  :- sibling(S, X), female(S).

uncle(U, X) :- parent(P, X), brother(U, P).
aunt(A, X)  :- parent(P, X), sister(A, P).

% cousin(X, Y): a parent of X and a parent of Y are siblings.
cousin(X, Y) :-
    distinct(X-Y, (parent(PX, X), sibling(PX, PY), parent(PY, Y))).

% second_cousin(X, Y): a parent of X and a parent of Y are cousins.
second_cousin(X, Y) :-
    distinct(X-Y, (parent(PX, X), cousin(PX, PY), parent(PY, Y))).

% ==================================================== recursive rules ==

% ancestor(A, D): A is a parent of D, or a parent of an ancestor of D.
% parent/2 runs before the recursive call, so each step moves one
% generation down. Written as ancestor(A, Z), parent(Z, D) instead, the
% rule calls itself before anything is bound and never terminates.
ancestor(A, D) :- parent(A, D).
ancestor(A, D) :- parent(A, Z), ancestor(Z, D).

descendant(D, A) :- ancestor(A, D).

% ancestor_at(A, D, N): A is an ancestor of D exactly N generations up.
ancestor_at(A, D, 1) :- parent(A, D).
ancestor_at(A, D, N) :- parent(A, Z), ancestor_at(Z, D, M), N is M + 1.

% grandparent(X, Y): the N = 2 case of the recursive rule, equivalent to
% parent(X, Z), parent(Z, Y) (the tests check that both agree).
grandparent(X, Y)       :- ancestor_at(X, Y, 2).
great_grandparent(X, Y) :- ancestor_at(X, Y, 3).
grandchild(X, Y)        :- grandparent(Y, X).

% ================================================ naming a relationship ==

% greats(K, Base, Title): Base with K "great-" prefixes (recursive).
greats(0, Base, Base).
greats(K, Base, Title) :-
    K > 0, K1 is K - 1,
    greats(K1, Base, Shorter),
    atom_concat('great-', Shorter, Title).

% generation_title(N, Base, Title): father, grandfather, great-grandfather.
generation_title(1, Base, Base).
generation_title(N, Base, Title) :-
    N >= 2, K is N - 2,
    atom_concat(grand, Base, Grand),
    greats(K, Grand, Title).

gendered(P, Male, _, Male)       :- male(P).
gendered(P, _, Female, Female)   :- female(P).

% relationship(X, Y, R): X is Y's R. Clauses are tried in order and the
% first match wins. It fails when the facts show no blood relationship.
relationship(X, Y, R) :- once(relation(X, Y, R)).

relation(X, Y, R) :-                       % father, grandmother, ...
    ancestor_at(X, Y, N),
    gendered(X, father, mother, Base), generation_title(N, Base, R).
relation(X, Y, R) :-                       % son, granddaughter, ...
    ancestor_at(Y, X, N),
    gendered(X, son, daughter, Base), generation_title(N, Base, R).
relation(X, Y, R) :-
    full_sibling(X, Y), gendered(X, brother, sister, R).
relation(X, Y, R) :-
    half_sibling(X, Y), gendered(X, 'half-brother', 'half-sister', R).
relation(X, Y, R) :-                       % uncle, great-aunt, ...
    ancestor_at(A, Y, N), sibling(X, A), K is N - 1,
    gendered(X, uncle, aunt, Base), greats(K, Base, R).
relation(X, Y, R) :-                       % nephew, great-niece, ...
    ancestor_at(A, X, N), sibling(A, Y), K is N - 1,
    gendered(X, nephew, niece, Base), greats(K, Base, R).
relation(X, Y, cousin)               :- cousin(X, Y).
relation(X, Y, 'second cousin')      :- second_cousin(X, Y).
relation(X, Y, 'cousin once removed') :- parent(P, Y), cousin(X, P).
relation(X, Y, 'cousin once removed') :- parent(P, X), cousin(P, Y).

% ======================================================= list queries ==

% all_of(Template, Goal, List): every distinct answer, sorted; [] if none
% (setof/3 alone fails when there are no answers).
all_of(T, G, L) :- ( setof(T, G, L) -> true ; L = [] ).

children_of(P, L)      :- all_of(C, parent(P, C), L).
siblings_of(P, L)      :- all_of(S, sibling(P, S), L).
cousins_of(P, L)       :- all_of(C, cousin(P, C), L).
grandchildren_of(P, L) :- all_of(G, grandparent(P, G), L).
ancestors_of(P, L)     :- all_of(A, ancestor(A, P), L).
descendants_of(P, L)   :- all_of(D, descendant(D, P), L).

% print_tree(P): P and their partner, then each child's subtree indented
% below (recursive). Children appear in the order of the parent/2 facts.
print_tree(P) :- print_tree(P, 0).

print_tree(P, Depth) :-
    Indent is Depth * 4, tab(Indent),
    all_of(Q, C^(parent(P, C), parent(Q, C), Q \= P), Partners),
    (   Partners == []
    ->  format("~w~n", [P])
    ;   atomic_list_concat([P|Partners], ' & ', Line), format("~w~n", [Line])
    ),
    Next is Depth + 1,
    forall(parent(P, C), print_tree(C, Next)).
