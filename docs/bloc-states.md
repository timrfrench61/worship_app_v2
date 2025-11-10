# Bloc States Reference

This document summarizes the key BLoCs under `lib/bloc/`, their events, states, fields, typical transitions, and short usage notes. Use this as a quick design/reference when wiring UI or writing tests.

---

## BulletinFormBloc

Purpose
- Manage a single bulletin's edit lifecycle: load from AppState, update individual fields, save/delete, and toggle publish/archive.

Events
- `LoadBulletin(BulletinEntry? bulletin)` — load an existing bulletin or an empty one.
- `UpdateBulletinField({ required String field, required dynamic value })` — update a single named field on the bulletin (e.g., `title`, `date`, `praiseSong1`).
- `UpdateBulletinAllFields(BulletinEntry entry)` — replace the form with the provided entry.
- `SaveBulletin()` — persist current bulletin (create or update via `Application.appState`).
- `DeleteBulletin()` — delete current bulletin (if persisted).
- `TogglePublishStatus()` — toggle `published` flag and persist via `Application.appState.updateBulletinPublishedStatus`.
- `ToggleArchiveStatus()` — toggle `archived` flag (currently updated in-memory by the bloc).

States
- `BulletinFormInitial` — initial state before load.
- `BulletinFormLoaded` — holds:
  - `BulletinEntry bulletin` — the current bulletin model
  - `BulletinFormController formController` — helper controller (initialized via `loadFromBulletin`) used by UI glue code
- `BulletinFormSaving` — emitted while saving.
- `BulletinFormSaved` — a marker state (present in file; bloc typically re-emits `BulletinFormLoaded` after save).
- `BulletinFormError(message)` — error state with message.

Typical transitions / notes
- `LoadBulletin` -> `BulletinFormLoaded` (either from AppState or provided entry).
- `UpdateBulletinField` -> `BulletinFormLoaded(updatedBulletin)` (the bloc emits a new loaded state with the changed field).
- `SaveBulletin` -> `BulletinFormSaving` -> (persist via Application.appState) -> `BulletinFormLoaded(reloadedBulletin)` or `BulletinFormError`.
- `TogglePublishStatus` -> `BulletinFormLoaded(updated)` and the change is persisted to `Application.appState.updateBulletinPublishedStatus`.
- `ToggleArchiveStatus` toggles archived in-memory (note: persistence for archive is not implemented here).

Testing tips
- Test `UpdateBulletinField` for common fields (title, date, praiseSong entries) and ensure `BulletinFormLoaded` contains expected copyWith results.
- Test `SaveBulletin` with both empty id (create) and existing id (update) and verify `Application.appState` is called/updated.

---

## BulletinListBloc

Purpose
- Load the list of bulletins from `Application.appState` and keep in sync by listening to `Application.appState` changes.

Events
- `LoadBulletins()` — load all bulletins.

States
- `BulletinListInitial`
- `BulletinListLoading`
- `BulletinListLoaded(List<BulletinEntry> bulletins)` — contains the current list
- `BulletinListError(String error)`

Typical transitions / notes
- On creation the bloc registers a listener on `Application.appState` and calls `add(LoadBulletins())` when the global state changes.
- `LoadBulletins` -> `BulletinListLoading` -> `BulletinListLoaded(bulletins)`.
- Remember to close the bloc (it removes the app state listener in `close()`).

Testing tips
- Mock `Application.appState` (or set its `bulletinEntries`) and verify `BulletinListLoaded` contains the expected list after `LoadBulletins`.

---

## BulletinPdfBloc

Purpose
- Generate a bulletin PDF and optionally preload ChordPro song data used in PDF rendering.

Events
- `GeneratePdf(BulletinEntry bulletin)` — calls `BulletinPdfService.printBulletin(bulletin)`.
- `PreloadChordProSongs(List<String> titles)` — warm-up preload for ChordPro assets (emits `ChordProSongsPreloaded` on completion).

States
- `BulletinTabbedInitial` — initial state.
- `BulletinPdfGenerating` — generation in progress.
- `BulletinPdfGenerated` — generation succeeded.
- `BulletinPdfError(String error)` — generation failed.
- `ChordProSongsPreloaded` — preload completed.

Typical transitions / notes
- `GeneratePdf` -> `BulletinPdfGenerating` -> `BulletinPdfGenerated` or `BulletinPdfError`.
- UI should show progress while in `BulletinPdfGenerating`, and show success/failure based on `BulletinPdfGenerated` / `BulletinPdfError`.
- Ensure a `BlocProvider` for `BulletinPdfBloc` is available to the UI that triggers `GeneratePdf` (e.g., detail screen / app-level provider).

Testing tips
- Mock `BulletinPdfService.printBulletin` to throw or succeed and verify the bloc emits the expected states.

---

## ChordProViewerBloc

Purpose
- Load a ChordPro song (from a `PraiseSong` repository or asset path) and expose a `ChordproSong` model to the UI for viewing or sharing.

Events
- `LoadSong({ String? id, String? assetPath })` — tries to find the song by id or asset path and load chordpro text via assets when available.
- `ShareSong()` — (handler present but stubbed) share logic.
- `AddToSetlist()` — (handler present but stubbed) add-to-setlist logic.

States
- `ChordProViewerInitial`
- `ChordProViewerLoading`
- `ChordProViewerLoaded(ChordproSong song)` — loaded and ready to render
- `ChordProViewerError(String error)`

Typical transitions / notes
- `LoadSong` -> `ChordProViewerLoading` -> `ChordProViewerLoaded` or `ChordProViewerError`.
- Loading attempts to locate a `PraiseSong` by id or by assetPath; if an asset path exists it tries to `rootBundle.loadString` the chordpro file.
- `ShareSong` and `AddToSetlist` are placeholders and should be implemented when UX requires share or setlist features.

Testing tips
- Mock `PraiseSongRepository` and `rootBundle.loadString` to exercise both code paths (full chordpro load vs. fallback metadata-only).

---

## Common notes & recommended next steps

- Persistence: `TogglePublishStatus` in `BulletinFormBloc` persists publish changes via `Application.appState.updateBulletinPublishedStatus`. Archive toggles are in-memory only — if you need archive persistence, add a corresponding `Application.appState` method and call it from `_onToggleArchiveStatus`.

- UI feedback: Add `BlocListener` wrappers to the bulletin edit/detail screens to show SnackBars for `BulletinFormSaving`, `BulletinFormSaved`, `BulletinFormError`, `BulletinPdfGenerating`, `BulletinPdfGenerated`, and `BulletinPdfError` so users get immediate feedback.

- Providers: Ensure `BulletinPdfBloc` (and other blocs) are provided in the widget tree where needed. Consider providing `BulletinPdfBloc` at the app or feature level if many screens will use it.

- Tests: Add unit tests per bloc for happy path + error cases; test `UpdateBulletinField` granular changes and `SaveBulletin` persistence.

- Diagrams: If useful, create a small sequence diagram for BulletinForm flow (load -> edit -> save -> persisted) and for PDF generation flow.

---

If you'd like, I can also:
- Add a short sequence diagram file (SVG or mermaid) under `docs/`.
- Create unit tests that assert the main state transitions for each bloc.

</content>