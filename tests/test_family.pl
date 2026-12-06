% test_family.pl - unit tests for family.pl (plunit).
% Run:  swipl -g run_tests -t halt tests/test_family.pl
:- use_module(library(plunit)).
:- ensure_loaded('../family').

:- begin_tests(facts).

test(thirty_one_people) :-
    setof(P, person(P), People), length(People, 31).
test(nobody_is_both_male_and_female, [fail]) :-
    male(P), female(P).
test(everyone_in_parent_facts_has_a_gender) :-
    forall(( parent(X, Y), member(P, [X, Y]) ), person(P)).
test(at_most_two_parents) :-
    forall(person(C), ( findall(P, parent(P, C), Ps), length(Ps, N), N =< 2 )).
test(nobody_is_their_own_ancestor, [fail]) :-
    ancestor(X, X).

:- end_tests(facts).

:- begin_tests(rules).

test(children) :-
    children_of(robert, [emily, jason, kevin]).
test(grandparent_equals_parent_of_parent) :-
    setof(X-Y, grandparent(X, Y), Recursive),
    setof(X-Y, Z^(parent(X, Z), parent(Z, Y)), Composed),
    Recursive == Composed.
test(siblings_have_no_duplicates) :-
    findall(X-Y, sibling(X, Y), All), sort(All, Unique),
    length(All, N), length(Unique, N).
test(sibling_is_symmetric) :-
    forall(sibling(X, Y), sibling(Y, X)).
test(nobody_is_their_own_sibling, [fail]) :-
    sibling(X, X).
test(full_and_half_siblings, [nondet]) :-
    full_sibling(sarah, michael),
    half_sibling(sarah, daniel),
    \+ full_sibling(sarah, daniel),
    \+ half_sibling(sarah, michael).
test(cousins_of_kevin) :-
    cousins_of(kevin, [chloe, michael, olivia, ryan, sarah]).
test(cousin_is_symmetric) :-
    forall(cousin(X, Y), cousin(Y, X)).
test(cousins_are_never_siblings, [fail]) :-
    cousin(X, Y), sibling(X, Y).
test(cousins_have_no_duplicates) :-
    findall(X-Y, cousin(X, Y), All), sort(All, Unique),
    length(All, N), length(Unique, N).
test(second_cousins, [nondet]) :-
    second_cousin(noah, lucas),
    second_cousin(mia, ava),
    \+ second_cousin(noah, mia).
test(uncles_and_aunts) :-
    findall(U, uncle(U, kevin), [james, david]),
    findall(A, aunt(A, kevin), [linda]).

:- end_tests(rules).

:- begin_tests(recursion).

test(descendants_of_arthur) :-
    descendants_of(arthur, D), length(D, 13),
    \+ memberchk(daniel, D).
test(descendant_is_inverse_of_ancestor) :-
    forall(ancestor(A, D), descendant(D, A)).
test(descendants_are_the_union_of_every_generation) :-
    setof(D, N^ancestor_at(arthur, D, N), ByGeneration),
    descendants_of(arthur, ByGeneration).
test(generation_depth, [nondet]) :-
    ancestor_at(arthur, noah, 3),
    \+ ancestor_at(arthur, noah, 2).
test(titles_built_recursively, [nondet]) :-
    generation_title(1, father, father),
    generation_title(2, mother, grandmother),
    generation_title(5, son, 'great-great-great-grandson').
test(relationship_names) :-
    forall(member(X-Y-R, [noah-arthur-'great-grandson',
                          helen-mia-'great-grandmother',
                          emily-kevin-sister,
                          daniel-sarah-'half-brother',
                          david-kevin-uncle,
                          linda-ava-'great-aunt',
                          chloe-david-daughter,
                          kevin-ryan-cousin,
                          leo-mia-'second cousin',
                          lucas-olivia-'cousin once removed']),
           relationship(X, Y, R)).
test(no_blood_relationship, [fail]) :-
    relationship(kevin, amy, _).

:- end_tests(recursion).
