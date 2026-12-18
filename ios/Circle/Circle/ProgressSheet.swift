import SwiftUI

struct ProgressSheet: View {
    @EnvironmentObject private var store: CircleStore
    @Environment(\.dismiss) private var dismiss

    let clubID: UUID
    @State var chapter: Int
    @State var page: Int

    var body: some View {
        NavigationStack {
            Form {
                Section("Where are you?") {
                    Stepper(value: $chapter, in: 1...80) {
                        HStack {
                            Text("Chapter")
                            Spacer()
                            Text("\(chapter)")
                                .foregroundStyle(.secondary)
                                .accessibilityIdentifier("progress-chapter-value")
                        }
                    }
                    .accessibilityIdentifier("progress-chapter")

                    Stepper(value: $page, in: 1...999) {
                        HStack {
                            Text("Page")
                            Spacer()
                            Text("\(page)")
                                .foregroundStyle(.secondary)
                                .accessibilityIdentifier("progress-page-value")
                        }
                    }
                    .accessibilityIdentifier("progress-page")
                }
                Section {
                    Text("Chapter \(chapter) · p. \(page)")
                        .font(.headline)
                        .accessibilityIdentifier("progress-preview")
                }
            }
            .navigationTitle("Update progress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateProgress(clubID: clubID, chapter: chapter, page: page)
                        dismiss()
                    }
                    .accessibilityIdentifier("save-progress")
                }
            }
        }
        .presentationDetents([.medium])
        .accessibilityIdentifier("progress-sheet")
    }
}
