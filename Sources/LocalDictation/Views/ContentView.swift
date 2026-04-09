import Foundation
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.updatedAt, order: .reverse) private var notes: [Note]

    @StateObject private var recordingManager = RecordingManager()
    @StateObject private var transcriptionManager = TranscriptionManager()

    @State private var selectedNoteID: UUID?
    @State private var editorText = ""
    @State private var isBootstrapping = true
    @State private var errorText: String?

    private var selectedNote: Note? {
        notes.first(where: { $0.id == selectedNoteID })
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedNoteID) {
                ForEach(notes) { note in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(note.title)
                            .font(.headline)
                            .lineLimit(1)
                        Text(note.updatedAt, style: .relative)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .tag(note.id)
                }
                .onDelete(perform: deleteNotes)
            }
            .navigationTitle("Swift Notes")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("New", action: createNote)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Delete", role: .destructive, action: deleteSelectedNote)
                        .disabled(selectedNote == nil)
                }
            }
        } detail: {
            VStack(spacing: 12) {
                HStack {
                    Label(transcriptionManager.activeModel.isEmpty ? "Loading..." : transcriptionManager.activeModel,
                          systemImage: "waveform.badge.mic")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    Spacer()
                    Text(transcriptionManager.status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Button {
                    onTapRecord()
                } label: {
                    Text(recordingManager.isRecording ? "Stop Recording" : "Start Recording")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(recordingManager.isRecording ? .red : .accentColor)
                .disabled(!transcriptionManager.modelReady && !recordingManager.isRecording)

                if recordingManager.isRecording {
                    Text("Recording: \(format(duration: recordingManager.elapsedSeconds))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                TextEditor(text: $editorText)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .onChange(of: editorText) { _, newValue in
                        saveCurrentNote(content: newValue)
                    }

                if let errorText {
                    Text(errorText)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
            .navigationTitle(selectedNote?.title ?? "Note")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await bootstrap()
        }
        .onChange(of: notes.map(\.id)) { _, _ in
            syncSelectedNoteIfNeeded()
        }
    }

    private func bootstrap() async {
        guard isBootstrapping else { return }
        isBootstrapping = false

        if notes.isEmpty {
            let note = Note(content: "")
            modelContext.insert(note)
            try? modelContext.save()
        }
        syncSelectedNoteIfNeeded()

        await transcriptionManager.initializeIfNeeded()
    }

    private func syncSelectedNoteIfNeeded() {
        if let selectedNote {
            editorText = selectedNote.content
            return
        }

        guard let first = notes.first else {
            selectedNoteID = nil
            editorText = ""
            return
        }
        selectedNoteID = first.id
        editorText = first.content
    }

    private func createNote() {
        let note = Note(content: "")
        modelContext.insert(note)
        try? modelContext.save()
        selectedNoteID = note.id
        editorText = ""
    }

    private func deleteSelectedNote() {
        guard let selectedNote else { return }
        modelContext.delete(selectedNote)
        try? modelContext.save()
        syncSelectedNoteIfNeeded()
    }

    private func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(notes[index])
        }
        try? modelContext.save()
        syncSelectedNoteIfNeeded()
    }

    private func saveCurrentNote(content: String) {
        guard let selectedNote else { return }
        selectedNote.update(content: content)
        try? modelContext.save()
    }

    private func onTapRecord() {
        errorText = nil
        if recordingManager.isRecording {
            guard let fileURL = recordingManager.stopRecording() else { return }
            Task {
                do {
                    let transcript = try await transcriptionManager.transcribe(fileURL: fileURL)
                    guard !transcript.isEmpty else { return }
                    let merged = editorText.isEmpty ? transcript : "\(editorText)\n\(transcript)"
                    editorText = merged
                    saveCurrentNote(content: merged)
                } catch {
                    errorText = error.localizedDescription
                }
            }
            return
        }

        Task {
            do {
                try await recordingManager.startRecording()
            } catch {
                errorText = error.localizedDescription
            }
        }
    }

    private func format(duration: TimeInterval) -> String {
        let total = Int(duration)
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
