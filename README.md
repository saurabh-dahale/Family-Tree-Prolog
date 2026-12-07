# Family Tree in Prolog

A family tree expressed as Prolog facts and rules, with queries for parent,
grandparent, sibling, cousin and descendant relationships.
MSCS-632, Advanced Programming Languages, Assignment 8.

The whole program is two things: facts stating what is directly known, and
rules deriving everything else. Nothing here computes a relationship. Each
rule names the conditions under which a relationship holds, and SWI-Prolog
searches for a way to satisfy them.

## Files

```
family_tree.pl     49 facts and every derived rule
queries.pl         the sample queries, runnable
tests.pl           73 checks over the rules
sample_output.txt  the captured output of queries.pl
```

## Running

```bash
swipl family_tree.pl              # interactive
?- children(maya, C).
?- cousins(iris, C).
?- descendants(maya, D).
?- halt.
```

```bash
swipl -q -f family_tree.pl -g demo -t halt queries.pl   # the sample queries
swipl -g run_tests -t halt tests.pl                     # the test suite
```

Requires SWI-Prolog 9 or later. Nothing outside the standard library is used,
and both files load without warnings.

## The family

Four generations, twenty people, invented. Two lines marry in so that
cousins, great-grandparents and in-laws all have real answers, and the fourth
generation gives the recursive rules something more than two levels to walk.

```
        arthur --+-- maya                  elena --+-- victor
                 |                                 |
     +-----------+-----------+                     |
     |           |           |                     |
  daniel      rosa          leo ------+------------+
  --+--       --+--         --+--     |
    |           |             |     nadia
  priya        sam            +-------+
    |           |                     |
  +-+--+     +--+--+              +----+----+
  |    |     |     |              |         |
 iris jonah kiran lila           omar      pia
  |
  +-- with quinn  --> tara
  +-- with rafael --> umi        (tara and umi are half-sisters)
```

## What is defined

**Required by the assignment**: `parent/2`, `male/1`, `female/1`,
`grandparent/2`, `sibling/2`, `cousin/2`, and recursion through `ancestor/2`
and `descendant/2`.

**Added beyond it**: `father`, `mother`, `child`, `son`, `daughter`,
`spouse`, `grandfather`, `grandmother`, `great_grandparent`, `brother`,
`sister`, `half_sibling`, `full_sibling`, `aunt`, `uncle`, `nephew`, `niece`,
`parent_in_law`, `sibling_in_law`, `generations_between/3`, and
`relationship/3`, which names the closest relationship between two people.

The user-facing queries are `children/2`, `siblings/2`, `cousins/2`,
`ancestors/2`, `descendants/2` and `are_cousins/2`.

## Three things worth knowing

**A sibling rule without a guard makes everyone their own sibling.** Two
people are siblings when they share a parent, and a person trivially shares a
parent with themselves. The `X \== Y` in `sibling/2` is the whole fix, and
without it every query still returns answers that look almost right. The same
guard is why cousins are not also siblings.

**A rule succeeds once per derivation, not once per answer.** `sibling/2`
returns full siblings twice, once through each shared parent, and `uncle/2`
returns each uncle twice because it has separate clauses for blood and
marriage. Section 6 of `sample_output.txt` shows the duplicates and then the
`setof/3` version that removes them. `setof/3` also *fails* rather than
returning `[]` when nothing matches, which is why `children_or_none/2` and
`siblings_or_none/2` exist.

**Clause order decides whether recursion terminates.** `ancestor/2` is
written as `parent(X, Z)` then `ancestor(Z, Y)`, which consumes a fact before
recursing and so terminates even when called with both arguments unbound. The
mirrored form can descend forever on the same data.

## Tests

```
$ swipl -g run_tests -t halt tests.pl
% All 73 tests passed
```

They cover each rule, and specifically the cases that catch the mistakes
above: nobody is their own sibling, cousins are never siblings, nobody is
their own ancestor, and `ancestor/2` terminates when called unbound.

The suite earned its place by failing. Two people had a single recorded
parent, which the rules quietly treated as half-siblings rather than flagging
as an omission, because what is absent from a declarative program is not
false but unknown.
