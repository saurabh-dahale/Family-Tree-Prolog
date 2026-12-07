% tests.pl
%
% Checks over every rule in family_tree.pl, using SWI-Prolog's plunit.
%
% Run: swipl -g run_tests -t halt tests.pl
%
% The cases worth having are not the ones that confirm the happy path. They
% are the ones that catch the two mistakes this program is prone to: a person
% coming back as their own sibling, and a recursive rule that does not stop.

:- use_module(library(plunit)).
:- consult(family_tree).

:- begin_tests(family_tree).

% ------------------------------------------------------------ basic facts
test(every_person_has_a_sex, [forall(person(P))]) :-
    ( male(P) -> true ; female(P) ).

test(no_one_is_both_sexes) :-
    \+ ( male(P), female(P) ).

test(no_one_parents_themselves) :-
    \+ parent(X, X).

% Everyone except the four founders should have exactly two parents, which
% catches a fact typed once instead of twice.
test(children_have_two_parents, [forall(( person(P), \+ founder(P) ))]) :-
    setof(Par, parent(Par, P), Parents),
    length(Parents, 2).

% ------------------------------------------------------------ grandparents
test(grandparent_direct, [nondet]) :-
    grandparent(maya, iris).

test(grandparent_not_parent) :-
    \+ grandparent(daniel, iris).

test(grandparents_of_tara) :-
    setof(G, grandparent(G, tara), Gs),
    Gs == [daniel, priya].

test(great_grandparent, [nondet]) :-
    great_grandparent(maya, tara),
    great_grandparent(arthur, tara).

% ------------------------------------------------------------ siblings
% The case that matters most: the X \== Y guard in sibling/2. Without it this
% test fails and almost nothing else does, which is what makes the mistake
% easy to ship.
test(nobody_is_their_own_sibling) :-
    \+ ( person(P), sibling(P, P) ).

test(siblings_of_rosa) :-
    siblings(rosa, S),
    S == [daniel, leo].

test(sibling_is_symmetric) :-
    forall(sibling(A, B), sibling(B, A)).

test(cousins_are_not_siblings) :-
    \+ ( cousin(X, Y), sibling(X, Y) ).

% tara and umi share iris but have different fathers, which is the only
% half-sibling pair in the tree and the reason half_sibling/2 earns its place.
test(half_siblings_are_tara_and_umi) :-
    setof(A-B, half_sibling(A, B), Pairs),
    Pairs == [tara-umi, umi-tara].

test(half_siblings_are_still_siblings, [nondet]) :-
    sibling(tara, umi).

test(half_siblings_are_not_full_siblings) :-
    \+ full_sibling(tara, umi).

test(full_siblings_exist, [nondet]) :-
    full_sibling(iris, jonah).

% ------------------------------------------------------------ cousins
test(cousins_of_iris) :-
    cousins(iris, C),
    C == [kiran, lila, omar, pia].

test(are_cousins_true, [nondet]) :-
    are_cousins(iris, kiran).

test(are_cousins_false_for_siblings) :-
    \+ are_cousins(iris, jonah).

test(cousin_is_symmetric) :-
    forall(cousin(A, B), cousin(B, A)).

% tara is a generation below the cousins, so she is not a cousin of any of
% them. This is the case a tree with only three generations cannot test.
test(tara_has_no_cousins) :-
    \+ cousin(tara, _).

% ------------------------------------------------------------ aunts, uncles
test(aunt_by_blood, [nondet]) :-
    aunt(rosa, iris).

test(uncle_by_blood, [nondet]) :-
    uncle(leo, iris).

test(aunt_by_marriage, [nondet]) :-
    aunt(nadia, iris).

test(uncle_by_marriage, [nondet]) :-
    uncle(sam, iris).

test(niece_and_nephew, [nondet]) :-
    niece(iris, rosa),
    nephew(jonah, rosa).

% ------------------------------------------------------------ recursion
% The termination tests. Each of these would hang rather than fail if the
% recursive clause were written the wrong way round, so a run that completes
% at all is itself the result.
test(ancestor_one_generation, [nondet]) :-
    ancestor(daniel, iris).

test(ancestor_three_generations, [nondet]) :-
    ancestor(maya, tara).

test(ancestor_terminates_unbound) :-
    findall(X-Y, ancestor(X, Y), Pairs),
    length(Pairs, N),
    N > 0.

test(nobody_is_their_own_ancestor) :-
    \+ ( person(P), ancestor(P, P) ).

test(descendants_of_maya) :-
    descendants(maya, D),
    D == [daniel, iris, jonah, kiran, leo, lila, omar, pia, rosa, tara, umi].

test(ancestors_of_tara) :-
    ancestors(tara, A),
    A == [arthur, daniel, iris, maya, priya, quinn].

test(descendant_is_inverse_of_ancestor) :-
    forall(ancestor(X, Y), descendant(Y, X)).

test(generations_between_counts, [nondet]) :-
    generations_between(maya, tara, N),
    N == 3.

% ------------------------------------------------------------ queries
test(children_of_maya) :-
    children(maya, C),
    C == [daniel, leo, rosa].

test(children_of_a_leaf_fails) :-
    \+ children(tara, _).

test(children_or_none_gives_empty_list) :-
    children_or_none(tara, C),
    C == [].

test(siblings_or_none_for_an_only_child) :-
    siblings_or_none(nadia, S),
    S == [].

% ------------------------------------------------------------ naming
% relationship/3 commits to its first answer, so each of these must return
% the specific name rather than a vaguer one that also holds.
test(relationship_prefers_sibling_over_cousin, [nondet]) :-
    relationship(iris, jonah, R),
    R == sibling.

test(relationship_prefers_grandparent_over_ancestor, [nondet]) :-
    relationship(maya, iris, R),
    R == grandparent.

test(relationship_cousin, [nondet]) :-
    relationship(iris, kiran, R),
    R == cousin.

test(relationship_spouse, [nondet]) :-
    relationship(arthur, maya, R),
    R == spouse.

test(relationship_falls_through_to_unrelated, [nondet]) :-
    relationship(tara, victor, R),
    R == unrelated.

:- end_tests(family_tree).
