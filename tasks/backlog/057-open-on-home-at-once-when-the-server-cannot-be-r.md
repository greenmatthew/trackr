---
id: 57
title: Open on Home at once when the server cannot be reached
milestone: M5
record: -
depends_on: []
---

## Goal

A signed-in phone with no way to its server opens on Home from what it has stored, straight away, instead of on a spinner until the HTTP client has given up.

## Done when

- [ ] signed in, with either container stopped, Home is on the screen within 3 s of the launch
- [ ] a session the server rejects still ends at the login screen
- [ ] `just test` is green
- [ ] seen working at the tier the commit's `Verified:` trailer names
- [ ] the decision record and the wiki still match the code

## Notes

The offline restore is [06-mobile-ux.md](../../docs/decisions/06-mobile-ux.md)'s. Found by task 056 on the emulator, 2026-12-23, with a signed-in account and no meals logged. From
`droidctl launch` until Home was on the screen: 33 s with `trackr-dev-backend-1` stopped, 14 s with
`trackr-dev-frontend-1` stopped. Only a spinner until then, and no text on the screen.

- `App.xaml.cs` awaits `AuthSession.RestoreAsync`, which awaits `GetMeAsync` through every retry of
  `AddStandardResilienceHandler` and reads the cached account only once that says `Unreachable`.
- A session the server *rejects* must still sign out. Showing the cached account first and acting on
  the answer when it comes keeps both; a shorter timeout on this one call is the smaller change.
- `wiki/Testing-the-Android-App.md` § Checking the offline path waits up to 60 s for it today.
