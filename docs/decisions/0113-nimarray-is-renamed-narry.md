---
title: nimarray is renamed narry
domain: How we work
status: accepted
date: 2026-12-26
touches: what a user types
look: Old records and old posts are renamed too, so that one name is enough to read them. The other way is to leave them as they were written.
---

## Context

The library has been called nimarray since its first day. Pietro, on 26 December 2026, wanted something short and playful, with "n array" or parts of it, and thought of narry. In an old
dialect of English *nary a* means "not a single one": nary a dependency, and nary a loop for you to write. It is also n and array, with n for Nim or for any number of dimensions.

He said of the name that it was "really growing on me", and on the same day chose to rename now and to release later.

Few people have installed the library, and it has not been announced. The change costs least now.

## Decision

- **The name is narry**, everywhere it is typed: the package, `import narry`, the switches (`-d:narryStop`), the module `narry_backends`, the C interface (`narry.h`, `narry_add`, `NARRY_ABI`), the repository and the site.
- **There is no second name.** No module `nimarray` that hands on to the new one, and no old switch that still works.
- **Nothing else keeps the old name**: old decision records, the human decisions, the titles of threads, the posts and their addresses all say narry, because they are read by people who know only that name. A post's
  code also runs when the page is built. The first version of this record left history as it was; Pietro read the result on the same day, and found it less readable.
- **Four exceptions**: patches, which fit a commit that says nimarray; the changelog up to 0.1.2; links to a file as it was at an old commit; and what is said about the rename itself.
- **The rename is a program**, `docs/devlog/data/from_nimarray_to_narry/rename.py`, which also brings an open branch across.
- **Nobody takes the old repository's name.** GitHub leads the old address to the new one for as long as no other repository has it.

## Consequences

- Until the next release narry is installed from its repository. Then the entry in Nim's package list changes its name to narry, and the install lines of the site become short again.
- No alias stays in that list: nobody depends on nimarray, and the name is left free for somebody else (Pietro). After that, 0.1 is installed from the repository, at its tag.
- A program written for 0.1 changes one word, in its imports and switches. The next release says so first.
- GitHub does not redirect a site, so links to the old one stop working. Pietro chose to leave it so: nimarray was very short lived.
- A measurement that takes the library from a commit before the rename runs from a checkout of that time.
