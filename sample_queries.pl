% sample_queries.pl - runs every sample query against family.pl and prints
% the answers the way the SWI-Prolog top level shows them.
% Run:  swipl sample_queries.pl      (the result is in expected_output.txt)
:- initialization(main, main).
:- ensure_loaded(family).

% section(Title, Queries)
section('1. Facts', [
    "parent(arthur, robert)",
    "female(susan)",
    "male(susan)" ]).
section('2. Children of a person', [
    "parent(robert, Child)",
    "children_of(linda, Children)",
    "children_of(noah, Children)" ]).
section('3. Grandparents (recursive ancestor_at/3 with N = 2)', [
    "grandparent(G, noah)",
    "grandchildren_of(walter, Grandchildren)",
    "great_grandparent(G, noah)" ]).
section('4. Siblings of a person', [
    "sibling(kevin, S)",
    "siblings_of(sarah, Siblings)",
    "full_sibling(sarah, S)",
    "half_sibling(sarah, S)",
    "brother(B, emily)" ]).
section('5. Cousins, uncles, and aunts', [
    "cousin(kevin, ryan)",
    "cousin(kevin, emily)",
    "cousins_of(kevin, Cousins)",
    "cousins_of(daniel, Cousins)",
    "second_cousin(noah, lucas)",
    "uncle(U, kevin)",
    "aunt(A, kevin)" ]).
section('6. Recursion: descendants and ancestors', [
    "descendants_of(arthur, Descendants)",
    "ancestors_of(noah, Ancestors)",
    "ancestor(walter, leo)",
    "ancestor(arthur, daniel)",
    "ancestor_at(A, leo, N)" ]).
section('7. Naming a relationship', [
    "relationship(noah, arthur, R)",
    "relationship(arthur, noah, R)",
    "relationship(daniel, michael, R)",
    "relationship(james, lucas, R)",
    "relationship(kevin, lucas, R)",
    "relationship(noah, lucas, R)",
    "relationship(kevin, amy, R)" ]).
section('8. The whole tree (recursive print_tree/1)', [
    "print_tree(walter)" ]).

main :-
    forall(section(Title, Queries),
           ( format("% ~w~n~n", [Title]),
             forall(member(Q, Queries), run(Q)) )).

run(Text) :-
    term_string(Goal, Text, [variable_names(Bindings)]),
    format("?- ~s.~n", [Text]),
    findall(Bindings, Goal, Answers),
    show(Bindings, Answers),
    nl.

show(_, [])       :- !, writeln('false.').
show([], _)       :- !, writeln('true.').
show(_, Answers)  :- show_all(Answers).

show_all([A])     :- !, show_one(A), writeln('.').
show_all([A|As])  :- show_one(A), writeln(' ;'), show_all(As).

show_one(Bindings) :-
    with_output_to(string(Line), foldl(show_binding, Bindings, "", _)),
    wrap(Line).

% wrap(Line): long answers (a list of 13 descendants) are broken after a
% comma at column 78, continuing under the first item of the list.
wrap(Line) :- string_length(Line, Len), Len =< 78, !, write(Line).
wrap(Line) :-
    sub_string(Line, Before, _, _, "["), !,
    Indent is Before + 1,
    split_string(Line, ",", " ", [First|Rest]),
    wrap_items(Rest, First, Indent).

wrap_items([], Current, _) :- write(Current).
wrap_items([Item|Items], Current, Indent) :-
    string_length(Current, Len), string_length(Item, ItemLen),
    (   Len + 2 + ItemLen =< 78
    ->  string_concat(Current, ", ", C1), string_concat(C1, Item, Next),
        wrap_items(Items, Next, Indent)
    ;   format("~s,~n", [Current]),
        length(Spaces, Indent), maplist(=(0' ), Spaces),
        string_codes(Pad, Spaces), string_concat(Pad, Item, Next),
        wrap_items(Items, Next, Indent)
    ).

show_binding(Name = Value, Sep, ", ") :-
    format("~s~w = ~W", [Sep, Name, Value, [quoted(true), spacing(next_argument)]]).
