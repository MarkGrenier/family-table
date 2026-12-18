import SwiftUI

struct ClubDetailView: View {
    @EnvironmentObject private var store: CircleStore
    let clubID: UUID

    @State private var showProgress = false
    @State private var nominationTitle = ""
    @State private var nominationAuthor = ""

    private let reactionChoices = ["💜", "🔥", "✨", "🍃", "📖", "💛", "😮", "👏"]

    var body: some View {
        Group {
            if let club = store.club(id: clubID) {
                content(club)
            } else {
                ContentUnavailableView("Club not found", systemImage: "book.closed")
            }
        }
        .onAppear {
            store.setFeaturedClub(clubID)
        }
    }

    @ViewBuilder
    private func content(_ club: BookClub) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header(club)
                progressSection(club)
                reactionsSection(club)
                nominationsSection(club)
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(club.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Update") { showProgress = true }
                    .accessibilityIdentifier("update-progress")
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                Button {
                    showProgress = true
                } label: {
                    Text("Update progress")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("update-progress-bottom")
                .accessibilityLabel("Update progress")

                Button {
                    store.markFinished(clubID: club.id)
                } label: {
                    Text(currentMember(club)?.finished == true ? "Finished" : "Mark finished")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(currentMember(club)?.finished == true)
                .accessibilityIdentifier("mark-finished")
                .accessibilityLabel(currentMember(club)?.finished == true ? "Finished" : "Mark finished")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)
        }
        .sheet(isPresented: $showProgress) {
            if let member = currentMember(club) {
                ProgressSheet(clubID: club.id, chapter: member.chapter, page: member.page)
            }
        }
    }

    private func header(_ club: BookClub) -> some View {
        HStack(alignment: .top, spacing: 16) {
            BookCoverView(book: club.book, cornerRadius: 10)
                .frame(width: 108)
                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
            VStack(alignment: .leading, spacing: 8) {
                Text("Currently Reading")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text(club.book.title)
                    .font(.title3.weight(.semibold))
                Text(club.book.author)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Invite code \(club.inviteCode)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                if let me = currentMember(club) {
                    Text(me.finished ? "You finished this book" : "You · \(me.progressLabel)")
                        .font(.subheadline.weight(.medium))
                        .padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func progressSection(_ club: BookClub) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Friends’ Progress")
                .font(.headline)
            VStack(spacing: 0) {
                ForEach(club.members) { member in
                    HStack(spacing: 12) {
                        MemberAvatar(member: member, size: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(member.id == store.currentUserID ? "\(member.name) (You)" : member.name)
                                    .font(.body.weight(.medium))
                                if member.finished {
                                    Text("Finished")
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.green.opacity(0.15), in: Capsule())
                                        .foregroundStyle(.green)
                                }
                            }
                            Text(member.progressLabel)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let reaction = member.reaction {
                            Text(reaction)
                                .font(.title3)
                        }
                    }
                    .padding(.vertical, 10)
                    if member.id != club.members.last?.id {
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 14)
            .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func reactionsSection(_ club: BookClub) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("React to a moment")
                .font(.headline)
            Text("Pick an emoji for where you are in the book.")
                .font(.caption)
                .foregroundStyle(.secondary)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 8) {
                ForEach(reactionChoices, id: \.self) { emoji in
                    Button {
                        store.setReaction(clubID: club.id, emoji: emoji)
                    } label: {
                        Text(emoji)
                            .font(.title2)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(
                                currentMember(club)?.reaction == emoji ? Color.accentColor.opacity(0.15) : Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("reaction-\(emoji)")
                    .accessibilityLabel("React \(emoji)")
                }
            }
            .padding(12)
            .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func nominationsSection(_ club: BookClub) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Next book")
                .font(.headline)
            VStack(alignment: .leading, spacing: 10) {
                if club.nominations.isEmpty {
                    Text("No suggestions yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(club.nominations) { nomination in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(nomination.title)
                                .font(.body.weight(.medium))
                            Text("\(nomination.author) · suggested by \(nomination.nominatedBy)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Divider()
                TextField("Title", text: $nominationTitle)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("nomination-title")
                TextField("Author", text: $nominationAuthor)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("nomination-author")
                Button("Add suggestion") {
                    store.addNomination(clubID: club.id, title: nominationTitle, author: nominationAuthor)
                    nominationTitle = ""
                    nominationAuthor = ""
                }
                .disabled(nominationTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("add-nomination")
            }
            .padding(14)
            .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func currentMember(_ club: BookClub) -> MemberProgress? {
        club.member(id: store.currentUserID)
    }
}
