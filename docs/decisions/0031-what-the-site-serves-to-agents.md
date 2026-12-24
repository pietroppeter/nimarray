---
title: The site serves agents an index and the Reference in Markdown, each file read whole in one fetch
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

Pietro asked, on 24 December 2026, to "plan a standard setup for agent like a LLMs txt", and to
look at how Great Docs from Posit does it. The post
[Docs that agents can read](../devlog/docs-for-agents/) read the `llms.txt` proposal (version
2.1), Great Docs, what other documentation tools do, and measured our site:

- `llms.txt` is a small Markdown index whose links lead to Markdown pages. Version 2.1 lets it
  sit under a path, as a GitHub Pages project site needs.
- It is read by agents at work, when something points them to it, and by almost nothing else:
  in Ahrefs' study of 137,210 sites, 97% of the files were not requested once in a month.
  Publishing one does not make agents find nimarray.
- Our site has no file for an agent. One agent's fetch tool read 100,000 of the 114,393
  characters of the Reference and missed its last module. The Reference as one Markdown file
  is 112,004 characters: also too long. As an index (18,315) and a file per module (the
  largest 30,646) each part is read whole.
- Great Docs also serves `llms-full.txt` (1.1 MB on its own site), a Markdown twin of every
  page, skills at `.well-known/agent-skills/`, an inventory and, behind a switch, WebMCP.
- tabelline already serves an `llms.txt`, its reference as `api.md` and `api.json`, and two
  skills, and nimarray's `tools/apidoc.nim` is a port of tabelline's.

The post gave four options: the index only (A); the index and the Reference in Markdown (B);
B and every page in Markdown with a button to copy it (C); everything Great Docs has (D).

## Decision

Option B. Pietro chose it on 24 December 2026, on a card that listed the four options: "B: index +
Reference in Markdown".

- The site serves an `llms.txt` at its root, in the format of the proposal's version 2.1,
  written when the site is built from data the site already has.
- The Reference is also served as Markdown (an index of one line per name, and a file per
  module) and as JSON, from `tools/apidoc.nim`.
- Every page names the `llms.txt` in its head, and its Markdown twin where it has one.
- A file meant for an agent is read whole in one fetch: CI checks a limit on its length, and
  that every link of `llms.txt` leads somewhere.
- The guide for agents that use nimarray (roadmap step `agents-guide`) is written as a skill,
  `skills/nimarray/SKILL.md`: the page is that file rendered, and the same file installs in an
  agent. A rule enters it with a case that fails without it.
- No `llms-full.txt`, no inventory, no WebMCP.

## Consequences

- One small tooling step builds it (`llms-txt` on the roadmap). The user guide, when it
  exists, gets a Markdown twin and becomes the first link of `llms.txt`.
- Markdown twins of the other living pages, with a button to copy a page, are a later step
  (`markdown-pages`): each block of `docs/blocks.nim` has to say how it is written in Markdown.
- When a module of the Reference grows past the limit, its Markdown is split by section.
- Skills at `.well-known/agent-skills/` come with the skill, and need
  `include-hidden-files: true` in the workflow that uploads the site.
- Options C and D stay open: a later record can take one of them up. Markdown twins of the
  living pages (C) are already a planned step, after the user guide.
