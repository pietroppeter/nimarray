---
title: A hard decision is made with a decision quiz
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

Pietro decides the things a later session could decide another way (decision 0001), often
from his phone, on subjects a thread has studied for an hour and he has not. A recommendation
with an "accept?" at the end gets a yes that is hard to tell from a guess.

On 23 December 2026 he proposed another way, in the project chat: "You present me with a short
explanation of a fact or something, and then you quiz me about what are the implications of
that, and that should help me actually take a more informed decision." He named two things he
had heard of: a Socratic skill by Jane Street, and Matt Pocock's *Grill me*
([mattpocock/skills](https://github.com/mattpocock/skills)), in which the agent questions the
person about a plan, one question at a time. We read only write-ups of the second, and did not
find the first; neither text was copied.

It was tried the same evening on decision 0006. In three rounds Pietro corrected two facts the
record had wrong (Nimony does have a package manager; a library need not keep to what both
standard libraries share), and the record was rewritten from his answers.

## Decision

Pietro, 24 December 2026, asked whether to add the decision quiz to the stage as the way hard
decisions are made: "ok". And on the next ones: "Run 2 and 4 as a quiz but add more context".

A decision quiz goes like this:

- **Only for hard decisions**: the ones that are costly to reverse, such as the public
  interface, a dependency, or what the reference is. Anything else gets a recommendation and a
  plain question, or is just done and reported.
- **A fact with its context, then a question.** A round gives one fact, with enough context to
  judge it without having read the code or the sources (what the thing is, why it matters
  here, where it was checked), and asks what follows from it. One question at a time.
- **At most three rounds.**
- **One fact cuts against the asker's own view.** The thread that asks has a favourite; at
  least one round gives the best fact against it.
- **The recommendation comes last**, after Pietro's answers, with where the thread still
  disagrees.
- **His answers go in the record**, in his words, and what he corrected is said.

## Consequences

- A decision takes about a quarter of an hour of Pietro's time, where a card took a tap. That
  is the point, and the reason it is kept for the hard ones.
- A quiz can show that the thread was wrong. The record then says so, as 0006 does.
- A record that came out of a quiz says so in its Decision section.
