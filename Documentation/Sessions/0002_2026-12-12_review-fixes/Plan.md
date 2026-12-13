# Plan: 0002_2026-12-12_review-fixes

Task: In words: library fixes from the test review | Shape: solo -- one area per item, one builder, one verifier | Status: running

## 1. Context

The fixes the user approved after reviewing the tests, with their tests, and the sweeps for three rules the review added. Nothing else changes. The previous session on the area is `Documentation/Sessions/0001_2026-12-12_tests/`, when the repo has one.

## 2. Decisions

The user answered "Sure" to each numbered item below, as worded here, unless a quote says otherwise.

- **D18 -- `AlignedGridLayout`.** "AlignedGridLayout has four layout bugs, such as wrapping too early. Suggest: fix all four." The four: it wraps one spacing early. It reports the last item's bottom as its height, rather than the tallest row's. It adds the wrapped item's own height to the gap above its row. A first item nearly as wide as the container starts under an empty row. The user also asked "what happens if one chip is soo long that it doesn't fit on one line?" -- measure and report it, change nothing about it beyond the four.
- **D19 -- Carousel.** "The carousel's center item can be off by one, and its velocity formula looks wrong. Suggest: fix both." `indexOfCenterItem` is off by one with an inset of half a stride or more.
- **D20 -- `ModuleVersion`.** "`ModuleVersion` accepts "1..2", ".5", and "1.". Suggest: reject them."
- **D21 -- Multipart builder.** "The multipart builder silently drops some files, and may mishandle the number 1 and nested arrays. Suggest: fix." An `NSNumber` 1 reads as a Boolean, nested arrays encode wrong, and an `AnyMultipartFormDataFile` that isn't a `MultipartFormDataFile` is dropped without a word.
- **D24 -- `toEdgeSet`.** "`LayoutDirectionVertical.toEdgeSet` returns an `Edge`. Suggest: return a set."
- **C1 -- Module qualifier.** "Swift.max should be Swift::max. [...] Do sweep if needed." -- every module qualifier in the repo's Swift, a type's included, such as `any Core::SessionManager`. A qualifier nothing clashes with is dropped instead. See `swift-idioms`.
- **C2 -- Caps comments.** "I had some comment with caps, such as "// CENTER". [...] we should probably use normal marks for them [...] All capps need to go everywhere!" -- every all-caps group label. `TODO`, `FIXME`, and acronyms stay. See `swift-code-organization`.
- **C3 -- Math out of views.** "I like this idea of "maths" or something, as it keeps logic out of views. [...] Plus, they are testable now." -- applies to math in a view this change touches anyway. No sweep for it.

Skill questions: none.

## 3. Contracts

None.

## 4. File Ownership

Every file the items touch, the builder's. `Documentation/Sessions/0002_2026-12-12_review-fixes/Plan.md`, the orchestrator's.

## 5. Units

One builder, alone in the tree.

## 6. Checks

- The commands in `CLAUDE.md` under Checks.
- End of change: the lint pass in `swift-lint` over the touched files, whole, and the build's warnings in them.

## Ledger

- Plan -- written -- `Plan.md`
- Build -- done -- `Handoffs/3-library.json`
- Verify -- seven findings, all applied -- `Handoffs/4-verify-library.json`
- Ruling: a carousel flick moves at least one item in its direction -- it did before, and the corrected velocity alone made a light flick spring back -- if wrong, one condition in `CarouselUICollectionViewFlowLayoutMath` goes
- Ruling: `AnyMultipartFormDataFile` gains a required `files(key:)` -- any conforming type then sends its files -- a client's own conforming type has to add it
- Ruling: the changelog's version headings take `##` -- Markdown files here never take `###` -- one replacement
- Checks -- `swift test` 580, iOS 621, no warnings
