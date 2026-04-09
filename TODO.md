# TODO - Swift Notes

## Priority 0 (must-do to run cleanly)

- [ ] Open in Xcode and confirm build on physical iPhone
- [ ] Verify WhisperKit model initialization succeeds on device
- [ ] Add visible error handling for model download/init failures

## Priority 1 (core product behavior)

- [ ] Add model picker in settings (default to `base`)
- [ ] Persist selected model across app launches
- [ ] Show model download progress and active model indicator
- [ ] Add transcript append/replace toggle per recording
- [ ] Add "new note after transcript" quick action

## Priority 2 (recording robustness)

- [ ] Add max recording length guard (start with 5 minutes)
- [ ] Add user warning if device is low on battery
- [ ] Add interruption handling (calls, Siri, route changes)
- [ ] Add explicit "transcribing, keep app foregrounded" banner

## Priority 3 (quality and UX)

- [ ] Mobile-first visual polish (spacing/typography hierarchy)
- [ ] Search notes by title/content
- [ ] Note pin/favorite support
- [ ] Export note as `.txt` and iOS share sheet
- [ ] Empty states and first-run onboarding copy

## Priority 4 (engineering quality)

- [ ] Unit tests for `Note` title generation/update behavior
- [ ] Add a lightweight diagnostics logger for on-device failures
- [ ] Add snapshot/UI tests for critical flows
- [ ] Add CI workflow for lint/build checks

## Future Ideas

- [ ] Optional local encryption for note content
- [ ] Folder/tag organization
- [ ] iCloud sync (opt-in, still privacy-first)
