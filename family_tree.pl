% family_tree.pl
%
% A family tree in Prolog, for MSCS-632 Assignment 8.
%
% The whole program is two things: facts that state what is directly known,
% and rules that derive everything else. Nothing below computes a
% relationship. Each rule says what would have to be true for the
% relationship to hold, and Prolog searches for a way to make it true.
%
% Run:   swipl family_tree.pl
%        ?- children(maya, C).
% Tests: swipl -g run_tests -t halt tests.pl
% Demo:  swipl -q -f family_tree.pl -g demo -t halt queries.pl
%
% The family is invented. Four generations, with two branches that marry in,
% so that cousins, great-grandparents and in-laws all have real answers.
%
%        arthur --+-- maya                  elena --+-- victor
%                 |                                 |
%     +-----------+-----------+                     |
%     |           |           |                     |
%  daniel      rosa          leo ------+------------+
%  --+--       --+--         --+--     |
%    |           |             |     nadia
%  priya        sam            +-------+
%    |           |                     |
%  +-+--+     +--+--+              +----+----+
%  |    |     |     |              |         |
% iris jonah kiran lila           omar      pia
%  |
%  +-- with quinn  --> tara
%  +-- with rafael --> umi        (tara and umi are half-sisters)
%
% Generation 1: arthur, maya, elena, victor
% Generation 2: daniel, rosa, leo (siblings), with priya, sam, nadia marrying in
% Generation 3: iris, jonah, kiran, lila, omar, pia
% Generation 4: tara, umi

% ============================================================ facts
%
% male/1 and female/1 are grouped by generation below rather than gathered by
% predicate, because that reads as a family tree rather than as two lists.
% Prolog warns about a discontiguous predicate unless told this is deliberate.
:- discontiguous male/1.
:- discontiguous female/1.

% The only facts are parent/2, male/1, female/1 and married/2. Every other
% relationship in this file is derived from these.

% ---- generation 1
male(arthur).      female(maya).
male(victor).      female(elena).

% ---- generation 2
male(daniel).      female(rosa).      male(leo).
female(priya).     male(sam).         female(nadia).

% ---- generation 3
female(iris).      male(jonah).
male(kiran).       female(lila).
male(omar).        female(pia).

% ---- generation 4, and the two men who fathered them
female(tara).      female(umi).
male(quinn).       male(rafael).

% parent(Parent, Child).
% Read as "Parent is a parent of Child". The argument order is fixed here and
% every rule below depends on it, which is the first thing that bites when
% writing Prolog: a predicate means whatever its arguments say it means, and
% nothing in the language catches the order being flipped.
parent(arthur, daniel).   parent(maya, daniel).
parent(arthur, rosa).     parent(maya, rosa).
parent(arthur, leo).      parent(maya, leo).

parent(victor, nadia).    parent(elena, nadia).

parent(daniel, iris).     parent(priya, iris).
parent(daniel, jonah).    parent(priya, jonah).

parent(rosa, kiran).      parent(sam, kiran).
parent(rosa, lila).       parent(sam, lila).

parent(leo, omar).        parent(nadia, omar).
parent(leo, pia).         parent(nadia, pia).

parent(iris, tara).       parent(quinn, tara).
parent(iris, umi).        parent(rafael, umi).

% married(A, B). Stated once per couple; spouse/2 below makes it symmetric.
married(arthur, maya).
married(victor, elena).
married(daniel, priya).
married(rosa, sam).
married(leo, nadia).

% ============================================================ basic rules

% A person is anyone who appears anywhere in the facts. Written as a
% disjunction over both argument positions so that a person with no recorded
% parents still counts.
person(X) :- male(X).
person(X) :- female(X).

% Anyone with no recorded parents: the four grandparents and the people who
% married into the family. Derived rather than listed, so it stays correct
% when the facts change.
founder(X) :- person(X), \+ parent(_, X).

father(X, Y) :- parent(X, Y), male(X).
mother(X, Y) :- parent(X, Y), female(X).

child(X, Y) :- parent(Y, X).
son(X, Y) :- child(X, Y), male(X).
daughter(X, Y) :- child(X, Y), female(X).

% Marriage is symmetric but stating it twice in the facts would mean every
% query returned each couple twice. One rule removes that duplication.
spouse(X, Y) :- married(X, Y).
spouse(X, Y) :- married(Y, X).

% ============================================================ grandparents

% The required rule. X is a grandparent of Y when there is some Z that X
% parents and that parents Y. Z is the link, and Prolog finds it rather than
% being told what it is.
grandparent(X, Y) :- parent(X, Z), parent(Z, Y).

grandfather(X, Y) :- grandparent(X, Y), male(X).
grandmother(X, Y) :- grandparent(X, Y), female(X).

great_grandparent(X, Y) :- parent(X, Z), grandparent(Z, Y).

% ============================================================ siblings

% Two people are siblings when they share a parent. The X \== Y is the whole
% difficulty of this rule: without it, everyone is their own sibling, because
% a person trivially shares a parent with themselves. It is the first place a
% beginner's family tree goes wrong and it fails silently, producing an
% answer that looks almost right.
sibling(X, Y) :-
    parent(P, X),
    parent(P, Y),
    X \== Y.

% sibling/2 above succeeds once per shared parent, so full siblings come back
% twice. This version commits to the first solution per pair, which is what a
% query asking "who are my siblings" actually wants.
sibling_once(X, Y) :-
    distinct_sibling(X, Y).

distinct_sibling(X, Y) :-
    setof(S, sibling(X, S), Siblings),
    member(Y, Siblings).

brother(X, Y) :- sibling(X, Y), male(X).
sister(X, Y) :- sibling(X, Y), female(X).

% Half-siblings share exactly one parent. The double negation is the
% interesting part: there must be no parent that both share other than the
% one already found.
half_sibling(X, Y) :-
    parent(P, X),
    parent(P, Y),
    X \== Y,
    \+ ( parent(Q, X), parent(Q, Y), Q \== P ).

full_sibling(X, Y) :-
    parent(P, X), parent(P, Y), X \== Y,
    parent(Q, X), parent(Q, Y), Q \== P.

% ============================================================ cousins

% The required rule. X and Y are cousins when their parents are siblings.
% The final X \== Y guards a case that cannot arise in this tree but would in
% one where two siblings have children with the same person.
cousin(X, Y) :-
    parent(A, X),
    parent(B, Y),
    sibling(A, B),
    X \== Y.

% ============================================================ aunts, uncles

% An aunt or uncle is the sibling of a parent, or married to one. Writing it
% as two clauses is Prolog's version of "or", and it means a query for uncles
% returns both the blood uncles and the ones who married in.
aunt(X, Y) :- parent(P, Y), sibling(X, P), female(X).
aunt(X, Y) :- parent(P, Y), sibling(S, P), spouse(X, S), female(X).

uncle(X, Y) :- parent(P, Y), sibling(X, P), male(X).
uncle(X, Y) :- parent(P, Y), sibling(S, P), spouse(X, S), male(X).

nephew(X, Y) :- sibling(Y, P), parent(P, X), male(X).
niece(X, Y) :- sibling(Y, P), parent(P, X), female(X).

% ============================================================ in-laws

parent_in_law(X, Y) :- spouse(Y, S), parent(X, S).
sibling_in_law(X, Y) :- spouse(Y, S), sibling(X, S).
sibling_in_law(X, Y) :- sibling(Y, S), spouse(X, S).

% ============================================================ recursion

% The required recursive rule, and the shape every Prolog course teaches:
% a base case that stops, and a recursive case that makes progress toward it.
%
% The base case is one generation up. The recursive case strips one
% generation and asks the smaller question. Progress is guaranteed because
% parent/2 is a finite set of facts with no cycles, so the chain of Z values
% must run out.
%
% Writing the recursive clause as ancestor(X, Z), parent(Z, Y) would also be
% correct, but the version below is the one that terminates when called with
% both arguments unbound, because it consumes a parent fact before recursing
% rather than after.
ancestor(X, Y) :- parent(X, Y).
ancestor(X, Y) :- parent(X, Z), ancestor(Z, Y).

% Descendant is ancestor with the arguments swapped. Prolog rules are
% relations, not functions, so one definition answers both directions and
% there is nothing to implement twice.
descendant(X, Y) :- ancestor(Y, X).

% How many generations apart two people are. The second clause counts up as
% the recursion unwinds, which is the usual way to carry an accumulator
% without a mutable variable.
generations_between(X, Y, 1) :- parent(X, Y).
generations_between(X, Y, N) :-
    parent(X, Z),
    generations_between(Z, Y, M),
    N is M + 1.

% ============================================================ queries
% The predicates the assignment asks to be queryable, collected together.
% Each uses setof to return a sorted list with no duplicates, because the
% underlying rules can succeed more than once per answer.

% Who are the children of a particular person?
children(Person, Children) :-
    setof(C, parent(Person, C), Children).

% Who are the siblings of a particular person?
siblings(Person, Siblings) :-
    setof(S, sibling(Person, S), Siblings).

% Is one person a cousin of another? cousin/2 answers directly; this version
% succeeds at most once rather than once per shared grandparent.
are_cousins(X, Y) :-
    cousin(X, Y), !.

cousins(Person, Cousins) :-
    setof(C, cousin(Person, C), Cousins).

% All descendants of a person, through the recursive rule.
descendants(Person, Descendants) :-
    setof(D, descendant(D, Person), Descendants).

ancestors(Person, Ancestors) :-
    setof(A, ancestor(A, Person), Ancestors).

% setof fails rather than returning [] when there are no answers, which is
% correct Prolog but surprising in a report. These wrappers give the empty
% list instead, which is what a reader expects of "the children of tara".
children_or_none(Person, Children) :-
    ( setof(C, parent(Person, C), Children) -> true ; Children = [] ).

siblings_or_none(Person, Siblings) :-
    ( setof(S, sibling(Person, S), Siblings) -> true ; Siblings = [] ).

% Name the relationship between two people, trying the most specific first.
% Order matters: sibling has to be tested before cousin would be, and the cut
% stops Prolog offering a second, vaguer answer on backtracking.
relationship(X, Y, parent)            :- parent(X, Y), !.
relationship(X, Y, child)             :- child(X, Y), !.
relationship(X, Y, sibling)           :- sibling(X, Y), !.
relationship(X, Y, grandparent)       :- grandparent(X, Y), !.
relationship(X, Y, great_grandparent) :- great_grandparent(X, Y), !.
relationship(X, Y, aunt_or_uncle)     :- ( aunt(X, Y) ; uncle(X, Y) ), !.
relationship(X, Y, niece_or_nephew)   :- ( niece(X, Y) ; nephew(X, Y) ), !.
relationship(X, Y, cousin)            :- cousin(X, Y), !.
relationship(X, Y, spouse)            :- spouse(X, Y), !.
relationship(X, Y, ancestor)          :- ancestor(X, Y), !.
relationship(X, Y, descendant)        :- descendant(X, Y), !.
relationship(X, Y, unrelated)         :- person(X), person(Y), X \== Y.
