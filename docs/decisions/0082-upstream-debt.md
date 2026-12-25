---
title: Upstream debt has a page
domain: How we work
status: proposed
touches: how we work
look: Whether these are the right projects and the right items. The other way was a mark in each file and no page, as before.
date: 2026-12-25
---

## Context

nimarray keeps what another project lacks (decision 0006): workarounds for Nim 2 and Nimony, blocks for the
pages that belong in nimib, a review mode with copies in five repositories. Three files of `src/` said where they should go. The rest was
in posts, in the page *Nim 2 and Nimony* and in chats.

Pietro, on 25 December 2026: "We should have an “upstream debt” page to keep updated that will track all the
things that might be brought upstream (eg nimib review mode, the nim vs Nimony stuff)." He also sees it as an optional
page of Operetta.

## Decision

- The page *Upstream debt* lists the items by the project they could go to, from `docs/data/upstream.json`. Each says
  what it is, what goes away here when it lands, where it is in the repository, and its state: noted, ready, sent, landed.
- An item is there because a change elsewhere would remove code or a trap here. The other differences between the
  compilers stay on *Nim 2 and Nimony*, which an item points to and does not repeat.
- The build checks it: a file marked `## upstream:` in `src/` must be in an item, and the files and findings an item names must exist.
- The page only tracks. What is sent, and when, is Pietro's choice.

## Consequences

- A pull request that adds a workaround or copies a piece adds an item.
- When a pin moves, the items of that project are looked at again, and a landed one takes our copy with it.
- For Operetta, the part to take is the data file, with its kinds and states, and the page that reads it. Nothing else is built for it now.
