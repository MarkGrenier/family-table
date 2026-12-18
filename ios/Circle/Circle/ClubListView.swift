import SwiftUI

struct ClubListView: View {
    @EnvironmentObject private var store: CircleStore
    @Binding var path: [UUID]
    @State private var showCreate = false
    @State private var showJoin = false

    var body: some View {
        List {
            Section {
                ForEach(store.joinedClubs) { club in
                    Button {
                        store.setFeaturedClub(club.id)
                        path.append(club.id)
                    } label: {
                        ClubRow(club: club)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("club-row-\(club.inviteCode)")
                }
            } header: {
                Text("Your clubs")
            }

            if !store.state.joinableClubs.isEmpty {
                Section {
                    ForEach(store.state.joinableClubs) { club in
                        HStack(spacing: 12) {
                            BookCoverView(book: club.book, cornerRadius: 6)
                                .frame(width: 44, height: 66)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(club.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text(club.book.title)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                Text("Code \(club.inviteCode)")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                            Spacer()
                            Button("Join") {
                                if let joined = store.joinClub(inviteCode: club.inviteCode) {
                                    path.append(joined.id)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .accessibilityIdentifier("join-\(club.inviteCode)")
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Open to join")
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Circle")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Join") { showJoin = true }
                    .accessibilityIdentifier("join-club")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreate = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("create-club")
                .accessibilityLabel("Create club")
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateClubSheet { club in
                path.append(club.id)
            }
        }
        .sheet(isPresented: $showJoin) {
            JoinClubSheet { club in
                path.append(club.id)
            }
        }
        .accessibilityIdentifier("club-list")
    }
}

private struct ClubRow: View {
    let club: BookClub

    var body: some View {
        HStack(spacing: 14) {
            BookCoverView(book: club.book, cornerRadius: 7)
                .frame(width: 54, height: 81)
            VStack(alignment: .leading, spacing: 4) {
                Text(club.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(club.book.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text("\(club.members.count) members · \(club.book.author)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

struct CreateClubSheet: View {
    @EnvironmentObject private var store: CircleStore
    @Environment(\.dismiss) private var dismiss
    var onCreate: (BookClub) -> Void

    @State private var name = ""
    @State private var title = ""
    @State private var author = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Club") {
                    TextField("Club name", text: $name)
                        .accessibilityIdentifier("create-name")
                }
                Section("Current book") {
                    TextField("Title", text: $title)
                        .accessibilityIdentifier("create-title")
                    TextField("Author", text: $author)
                        .accessibilityIdentifier("create-author")
                }
            }
            .navigationTitle("New club")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        if let club = store.createClub(name: name, title: title, author: author) {
                            dismiss()
                            onCreate(club)
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("create-confirm")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct JoinClubSheet: View {
    @EnvironmentObject private var store: CircleStore
    @Environment(\.dismiss) private var dismiss
    var onJoin: (BookClub) -> Void

    @State private var code = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Invite code", text: $code)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("join-code")
                } footer: {
                    Text("Try NIGHTREAD to join Nightstand Club.")
                }
                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Join a club")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Join") {
                        if let club = store.joinClub(inviteCode: code) {
                            dismiss()
                            onJoin(club)
                        } else {
                            errorMessage = "No club matches that code."
                        }
                    }
                    .disabled(code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("join-confirm")
                }
            }
        }
        .presentationDetents([.medium])
    }
}
