# MSCS-632 Assignment 8: Building a Family Tree in Prolog

A four-generation family tree in SWI-Prolog. Facts record who is a parent of
whom and who is male or female. Rules derive every other relationship from
those facts, and recursive rules answer questions about indirect
relationships such as all the descendants of a person.

Tested with SWI-Prolog 8.4.2 on Ubuntu 22.04. The family is fictional.

## The family

The output of `print_tree(arthur)` and `print_tree(walter)`. Robert married
Susan, so Kevin, Emily, and Jason appear under both sets of grandparents.
Paul also has a son, Daniel, with Rachel, so Daniel is a half-brother of
Sarah and Michael.

```
arthur & margaret
    robert & susan
        kevin & amy
            noah
            mia
        emily
        jason
    linda & paul
        sarah & tom
            lucas
        michael
    james & karen
        olivia & ethan
            ava

walter & helen
    susan & robert
        kevin & amy
            noah
            mia
        emily
        jason
    david & nancy
        ryan & grace
            leo
        chloe
```

## Files

| File | Contents |
|---|---|
| `family.pl` | facts (`parent/2`, `male/1`, `female/1`) and all rules |
| `sample_queries.pl` | runs 34 sample queries and prints the answers as the top level shows them |
| `expected_output.txt` | the output of `swipl sample_queries.pl` |
| `tests/test_family.pl` | 24 plunit tests |
| `tests/check.sh` | runs everything: load check, unit tests, sample-query diff, pitfalls |
| `examples/pitfalls.pl` | four mistakes made while writing the rules, run against the real facts |

## Rules

| Rule | Meaning |
|---|---|
| `child/2`, `father/2`, `mother/2`, `son/2`, `daughter/2` | direct relationships from `parent/2` plus gender |
| `sibling(X, Y)` | X and Y share at least one parent (`distinct/2` removes the duplicate answer full siblings would give) |
| `full_sibling/2`, `half_sibling/2`, `brother/2`, `sister/2` | refinements of `sibling/2` |
| `uncle/2`, `aunt/2` | a brother or sister of a parent |
| `cousin(X, Y)` | a parent of X and a parent of Y are siblings |
| `second_cousin(X, Y)` | a parent of X and a parent of Y are cousins |
| `ancestor/2`, `descendant/2` | recursive: a parent, or a parent of an ancestor |
| `ancestor_at(A, D, N)` | recursive: A is an ancestor of D exactly N generations up |
| `grandparent/2`, `great_grandparent/2`, `grandchild/2` | `ancestor_at/3` with N = 2 or 3 |
| `relationship(X, Y, R)` | names how X is related to Y: `'great-grandson'`, `'half-brother'`, `'great-uncle'`, `'cousin once removed'`, ... (titles built by the recursive `greats/3`) |
| `children_of/2`, `siblings_of/2`, `cousins_of/2`, `grandchildren_of/2`, `ancestors_of/2`, `descendants_of/2` | every answer as a sorted list, `[]` if none |
| `print_tree/1` | recursive: prints a person, their partner, and every descendant, indented by generation |

## Running

```bash
swipl family.pl            # then ask questions at the ?- prompt
swipl sample_queries.pl    # prints every sample query and its answers
tests/check.sh             # runs all the checks
```

```prolog
?- parent(robert, Child).
Child = kevin ;
Child = emily ;
Child = jason.

?- siblings_of(sarah, Siblings).
Siblings = [daniel, michael].

?- cousin(kevin, ryan).
true.

?- descendants_of(arthur, Descendants).
Descendants = [ava, emily, james, jason, kevin, linda, lucas, mia, michael,
               noah, olivia, robert, sarah].

?- relationship(james, lucas, R).
R = 'great-uncle'.
```

`relationship(kevin, amy, R)` is `false`: Kevin and Amy are married, but the
facts record only parents, and Prolog treats anything it cannot prove as
false (the closed-world assumption).

## Pitfalls (`examples/pitfalls.pl`)

```
1. without distinct/2:  sibling(kevin, S) gives [emily,jason,emily,jason]
   with distinct/2:     sibling(kevin, S) gives [emily,jason]

2. X \= Y first:        sibling(kevin, S) gives []

3. left recursion:     ancestor(arthur, D) ran out of memory (stack)

4. setof/3 with no answers fails instead of giving [];
   all_of/3 wraps it:   children_of(noah, C) gives []
```
