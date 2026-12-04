# Tasks

## 1. Confirm the model is gone

- [x] 1.1 Verify no first-party code or test implements the removed model (track-name uniqueness, marker-to-track assignment, delete refusal). Record the grep result here. A grep for track-name uniqueness, marker-to-track assignment, and delete refusal in `src`, `scripts`, and `tests` found no implementation.

## 2. Retire the spec

- [x] 2.1 Archive with `openspec archive retire-marker-tracks-spec` so the CLI removes the main spec. Verify `openspec list --specs` no longer shows marker-tracks.
