# Bulletin Form State Flow Outline

This document outlines the main state update paths for the bulletin form feature in the Bloc architecture.

## 1. Initial Load
- **Trigger:** App or screen starts, or user navigates to edit/create bulletin.
- **Event:** `LoadBulletin(BulletinEntry? bulletin)`
- **Bloc Handler:** `_onLoadBulletin`
- **Source of Data:**
  - If `bulletin` is provided: loads from `Application.appState.bulletinEntries` by id, or uses the provided `bulletin`.
  - If `bulletin` is null: keeps current Bloc state (if any), or loads empty bulletin.
- **State Emitted:** `BulletinFormLoaded(bulletin)`

## 2. Field Update (e.g., editing a praise song)
- **Trigger:** User edits a field in the form (e.g., via UI widget callback).
- **Event:** `UpdateBulletinField(field: String, value: dynamic)`
- **Bloc Handler:** `_onUpdateBulletinField`
- **Source of Data:**
  - Uses the current Bloc state (`state.bulletin`), updates the specified field.
- **State Emitted:** `BulletinFormLoaded(updatedBulletin)`
- **Note:** No reload from app state; Bloc state is the single source of truth during editing.

## 3. Save Bulletin
- **Trigger:** User presses save button.
- **Event:** `SaveBulletin()`
- **Bloc Handler:** `_onSaveBulletin`
- **Source of Data:**
  - Uses the current Bloc state (`state.bulletin`).
  - Persists to `Application.appState` (add or update).
  - Reloads from `Application.appState` after save.
- **State Emitted:**
  - `BulletinFormSaving`
  - `BulletinFormLoaded(reloadedBulletin)` (after save)
  - `BulletinFormError` (on error)

## 4. Delete Bulletin
- **Trigger:** User presses delete button.
- **Event:** `DeleteBulletin()`
- **Bloc Handler:** `_onDeleteBulletin`
- **Source of Data:**
  - Uses the current Bloc state (`state.bulletin`).
  - Removes from `Application.appState`.
- **State Emitted:** `BulletinFormLoaded(BulletinEntry.empty())`

## 5. Toggle Publish/Archive
- **Trigger:** User toggles publish or archive status.
- **Event:** `TogglePublishStatus()` or `ToggleArchiveStatus()`
- **Bloc Handler:** `_onTogglePublishStatus` / `_onToggleArchiveStatus`
- **Source of Data:**
  - Uses the current Bloc state (`state.bulletin`).
  - Updates the relevant field.
- **State Emitted:** `BulletinFormLoaded(updatedBulletin)`

## 6. External Reload (Explicit Reset)
- **Trigger:** User or system explicitly requests reload/reset.
- **Event:** `LoadBulletin(BulletinEntry? bulletin)`
- **Bloc Handler:** `_onLoadBulletin`
- **Source of Data:**
  - Loads from `Application.appState` or provided bulletin.
- **State Emitted:** `BulletinFormLoaded(bulletin)`

---

**Key Principle:**
- During editing, the Bloc state is the single source of truth. Only explicit reloads or saves interact with the global app state.
- Field updates never reload from the global app state.
