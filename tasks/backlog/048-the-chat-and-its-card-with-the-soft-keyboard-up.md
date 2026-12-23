---
id: 48
title: The chat and its card with the soft keyboard up
milestone: M9
record: -
depends_on: []
---

## Goal

On a phone with no hardware keyboard, the on-screen keyboard must not cover the chat's text box or
the confirmation card's editable figures.

## Done when

- [x] the emulator shows the soft keyboard (it does, since task 056)
- [ ] checked with the keyboard up: the chat's text box, the confirmation card, Goals, Body metrics,
      sign-in and registration; fixed where anything is covered
- [ ] `just test` is green
- [ ] seen working at the tier the commit's `Verified:` trailer names
- [ ] the decision record and the wiki still match the code

## Notes

Filed from the survey of the otter, nautilus, nudge and dnd-near boards on 2026-10-26.

Sources: otter 345, 346 and `~/programs/otter/docs/api-notes.md:656-657`.

- Today `ChatPage.xaml:271` relies on `SafeAreaEdges` including `SoftInput`, and nothing sets a
  soft-input mode, so the activity pans — MAUI's default. Otter read the MAUI 10.0.100 source: under
  pan, `SafeAreaExtensions` returns `Consumed` with no padding, so `SoftInput` does nothing; and
  `adjustResize` does nothing under API 35+ edge-to-edge.
- **Never seen** until task 056: the emulator it replaced hid the soft keyboard, and there has been
  no phone run (026). `droidctl`'s shows it on every focused field, and `droidctl key ESCAPE` closes
  it. First looks there: the server address and its button stay clear of it, and the chat's text box
  rises to sit on it, with the bottom edge of the `+` and *Send* buttons just under its top.
