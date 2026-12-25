---
title: A post has a code and a number
domain: How we work
status: accepted
date: 2026-12-25
touches: how we work
look: The number replaces the letter everywhere a reader sees it. The other way was one running number for all posts, which would not say what a post is.
---

## Context

A devlog post was named by its day and a letter, `25 Dec 2026 AQ` (decision 0005, from nimaki). The letter only ordered the posts of a day. It
said nothing about the post, it started again every morning, and on the third day it ran past Z.

Pietro, on 25 December 2026, reviewing the Devlog page: "We could have a code plus number. Code is a short code for type of article, number is
progressive article eg side.1, tool.3. The full ref for an article might also contain the date." He chose `research` in full over `res`. He saw the Devlog page with the numbers
the same day, asked for a filter by kind ("I want to be able to filter by type in devlog") and accepted it as shown.

## Decision

- A post's number is a code and a number: `research`, `plan`, `build`, `tool`, `perf`, `side`, `release`. The numbers of a code go up by one.
- The full reference is `side.16 · 25 Dec 2026`. A tile of the Devlog page has the number alone, because its colour is the code.
- A number never changes once it is on `main`, not even when the post changes kind. A gap is fine.
- The codes on the Devlog page are tags to press: one shows only the posts of its kind.
- Addresses stay as they are, made from the title. `devlog/#side.16` leads to the card of a post.
- The first line of a notebook holds it: `## devlog: 26 Dec 2026 17:45 side.17 | Title | Lede`. The hour, in UTC, orders the posts of a
  day and is not shown. An hour needs no agreement between threads that write at once, where a second running number would.
- The posts there were got their numbers in the order of their days and letters. They keep the letter in the first line, in place of an hour:
  the letter is the order they were given, and the hour each was merged is often another.

## Consequences

- Two posts with one number fail the build. Threads that run at once are given their numbers with the task, as with decisions.
- A post begun with a letter alone, dated 25 December 2026 or before, still builds and shows its letter until it gets a number.
- A new kind of post needs a code in `postCodes` (`docs/blocks.nim`).
