% queries.pl
%
% The sample queries for the report, run against family_tree.pl so that the
% output in the document is transcribed from a real session rather than
% written out by hand.
%
% Run: swipl -q -g demo -t halt queries.pl
%
% The file loads family_tree.pl itself, so the command above is enough. Passing
% the facts explicitly, as in -f family_tree.pl, also works and loads them once.
%
% Each entry below is the query exactly as it would be typed at the ?- prompt,
% paired with the goal that produces its answer. The printer shows the query
% and then what Prolog returned, in the order the assignment asks for them.

:- use_module(library(lists)).
:- ensure_loaded(family_tree).

% ---------------------------------------------------------------- printing

banner(Text) :-
    format("~n~w~n", [Text]),
    atom_length(Text, N),
    forall(between(1, N, _), write('-')),
    nl.

% Shows a query and its single answer binding.
ask(QueryText, Goal, Var) :-
    format("?- ~w.~n", [QueryText]),
    (   call(Goal)
    ->  format("   ~w.~n", [Var])
    ;   format("   false.~n")
    ).

% Shows a query that is a yes or no question.
ask_bool(QueryText, Goal) :-
    format("?- ~w.~n", [QueryText]),
    (   call(Goal)
    ->  format("   true.~n")
    ;   format("   false.~n")
    ).

% Shows every solution of a nondeterministic goal, the way the interactive
% toplevel does when the user keeps pressing semicolon.
ask_all(QueryText, Template, Goal) :-
    format("?- ~w.~n", [QueryText]),
    (   findall(Template, Goal, Results),
        Results \== []
    ->  forall(member(R, Results), format("   ~w ;~n", [R])),
        format("   false.~n")
    ;   format("   false.~n")
    ).

% ------------------------------------------------------------------- demo

demo :-
    banner('1. Basic facts'),
    ask_all('male(X)', X1, (male(X1))),
    ask('setof(X, female(X), Women)', setof(X2, female(X2), Women), Women),
    ask_bool('parent(daniel, iris)', parent(daniel, iris)),
    ask_bool('parent(iris, daniel)', parent(iris, daniel)),

    banner('2. Who are the children of a particular person?'),
    ask('children(maya, C)', children(maya, C1), C1),
    ask('children(iris, C)', children(iris, C2), C2),
    ask('children_or_none(tara, C)', children_or_none(tara, C3), C3),

    banner('3. Who are the siblings of a particular person?'),
    ask('siblings(rosa, S)', siblings(rosa, S1), S1),
    ask('siblings(iris, S)', siblings(iris, S2), S2),
    ask('siblings_or_none(nadia, S)', siblings_or_none(nadia, S3), S3),

    banner('4. Grandparents'),
    ask_all('grandparent(G, tara)', G1, grandparent(G1, tara)),
    ask_bool('grandparent(maya, iris)', grandparent(maya, iris)),
    ask_bool('grandparent(daniel, iris)', grandparent(daniel, iris)),
    ask_all('great_grandparent(G, tara)', G2, great_grandparent(G2, tara)),

    banner('5. Is one person a cousin of another?'),
    ask_bool('are_cousins(iris, kiran)', are_cousins(iris, kiran)),
    ask_bool('are_cousins(iris, jonah)', are_cousins(iris, jonah)),
    ask('cousins(iris, C)', cousins(iris, C4), C4),
    ask('cousins(omar, C)', cousins(omar, C5), C5),

    banner('6. Aunts, uncles, nieces and nephews'),
    % uncle/2 has two clauses, one for blood and one for marriage, and
    % sibling/2 succeeds once per shared parent. Both sources of repetition
    % show up here, which is why the raw query repeats each answer and the
    % setof version does not.
    ask_all('uncle(U, iris)', U1, uncle(U1, iris)),
    ask('setof(U, uncle(U, iris), Us)', setof(U2, uncle(U2, iris), Us1), Us1),
    ask('setof(A, aunt(A, iris), As)', setof(A1, aunt(A1, iris), As1), As1),
    ask('setof(N, niece(N, rosa), Ns)', setof(N1, niece(N1, rosa), Ns1), Ns1),

    banner('7. Half siblings'),
    ask_bool('sibling(tara, umi)', sibling(tara, umi)),
    ask_bool('full_sibling(tara, umi)', full_sibling(tara, umi)),
    ask_bool('half_sibling(tara, umi)', half_sibling(tara, umi)),

    banner('8. Recursion: ancestors and descendants'),
    ask('descendants(maya, D)', descendants(maya, D1), D1),
    ask('descendants(rosa, D)', descendants(rosa, D2), D2),
    ask('ancestors(tara, A)', ancestors(tara, A2), A2),
    ask_bool('ancestor(maya, tara)', ancestor(maya, tara)),
    ask('generations_between(maya, tara, N)',
        generations_between(maya, tara, N1), N1),

    banner('9. Naming a relationship'),
    ask('relationship(iris, jonah, R)', relationship(iris, jonah, R1), R1),
    ask('relationship(maya, iris, R)', relationship(maya, iris, R2), R2),
    ask('relationship(iris, kiran, R)', relationship(iris, kiran, R3), R3),
    ask('relationship(rosa, iris, R)', relationship(rosa, iris, R4), R4),
    ask('relationship(tara, victor, R)', relationship(tara, victor, R5), R5),

    banner('10. The remaining rules, one query each'),
    % The assignment asks for output demonstrating every relationship rule,
    % so the rules not already exercised above get one query apiece.
    ask('setof(X, person(X), People)', setof(P1, person(P1), Ps), Ps),
    ask('setof(X, founder(X), Founders)', setof(F1, founder(F1), Fs), Fs),
    ask_all('father(F, iris)', F2, father(F2, iris)),
    ask_all('mother(M, iris)', M1, mother(M1, iris)),
    ask_all('child(C, rosa)', C6, child(C6, rosa)),
    ask_all('son(S, rosa)', S4, son(S4, rosa)),
    ask_all('daughter(D, rosa)', D3, daughter(D3, rosa)),
    ask_all('spouse(S, rosa)', S5, spouse(S5, rosa)),
    ask('setof(G, grandfather(G, tara), Gs)',
        setof(G3, grandfather(G3, tara), Gs3), Gs3),
    ask('setof(G, grandmother(G, tara), Gs)',
        setof(G4, grandmother(G4, tara), Gs4), Gs4),
    ask_all('brother(B, iris)', B1, brother(B1, iris)),
    ask('setof(S, sister(S, jonah), Ss)',
        setof(S6, sister(S6, jonah), Ss6), Ss6),
    ask('setof(N, nephew(N, rosa), Ns)',
        setof(N2, nephew(N2, rosa), Ns2), Ns2),
    ask_all('descendant(D, iris)', D4, descendant(D4, iris)),
    ask('setof(P, parent_in_law(P, priya), Ps)',
        setof(P2, parent_in_law(P2, priya), Ps2), Ps2),
    ask('setof(S, sibling_in_law(S, priya), Ss)',
        setof(S7, sibling_in_law(S7, priya), Ss7), Ss7),

    banner('11. The guards that keep the rules honest'),
    ask_bool('sibling(iris, iris)', sibling(iris, iris)),
    ask_bool('cousin(iris, jonah)', cousin(iris, jonah)),
    ask_bool('ancestor(maya, maya)', ancestor(maya, maya)),
    nl.
