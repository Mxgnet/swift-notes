# Swift Notes

Privacy-first iOS dictation app built with SwiftUI, SwiftData, and WhisperKit.

## Goal

- Record voice notes on iPhone.
- Transcribe on-device (no cloud backend).
- Save, edit, and manage notes locally.

## Current Status

- XcodeGen project scaffold is set up.
- Notes list/editor with SwiftData exists.
- Recording flow via `AVAudioRecorder` exists.
- WhisperKit wiring exists for file transcription.
- Initial app branding renamed to **Swift Notes**.

## Project Structure

- `project.yml` - XcodeGen project definition
- `Sources/LocalDictation/Models` - SwiftData models
- `Sources/LocalDictation/Managers` - recording/transcription managers
- `Sources/LocalDictation/Views` - SwiftUI screens

## Setup

1. Install Xcode 16+.
2. Ensure the active dev directory points to Xcode:
   - `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
3. Generate/update project:
   - `xcodegen generate`
4. Open:
   - `SwiftNotes.xcodeproj`
5. Run on a physical iPhone (WhisperKit model downloads happen on first run).

## Privacy Model

- Audio is recorded locally on-device.
- Transcription runs on-device through WhisperKit.
- Notes are stored in local SwiftData storage.
- No server API is required.

## Next Development Areas

- Model picker/settings (`base`, `small`, `distil-large-v3` where supported)
- Download/model loading progress UI
- Better recording/transcription state UX
- Export/share notes
- App icon + production polish

See `TODO.md` for prioritized implementation tasks.
