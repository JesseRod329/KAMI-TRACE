# Versioning and Tagging Policy

## Versioning

KAMI TRACE uses semantic versioning:

- `MAJOR`: breaking product or platform changes.
- `MINOR`: new features and substantial UX improvements.
- `PATCH`: bug fixes and non-breaking quality updates.

Example: `1.5.0`

## Build Numbers

- Increment `CURRENT_PROJECT_VERSION` for every App Store Connect upload.
- Keep build numbers strictly increasing per version.

## Git tags

- Use annotated tags for shipped releases.

```bash
git tag -a v1.5.0 -m "KAMI TRACE v1.5.0"
git push origin v1.5.0
```

## Branching

- Default branch: `main`
- Feature/refactor branches: `codex/*`
