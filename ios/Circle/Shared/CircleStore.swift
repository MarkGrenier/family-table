import Foundation
import WidgetKit

final class CircleStore: ObservableObject {
    static let appGroupID = "group.app.circle.ios"
    static let storageKey = "circle.state.v1"
    static let shared = CircleStore()

    @Published private(set) var state: CircleState

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults? = UserDefaults(suiteName: CircleStore.appGroupID)) {
        self.defaults = defaults ?? .standard
        if let loaded = Self.load(from: self.defaults, decoder: decoder) {
            state = loaded
        } else {
            state = CircleSeed.makeState()
            persist(reloadWidgets: false)
        }
    }

    var currentUserID: UUID { state.currentUserID }

    var joinedClubs: [BookClub] { state.joinedClubs }

    var featuredClub: BookClub? {
        state.club(id: state.featuredClubID) ?? state.joinedClubs.first
    }

    func club(id: UUID) -> BookClub? {
        state.club(id: id)
    }

    func reloadFromDisk() {
        if let loaded = Self.load(from: defaults, decoder: decoder) {
            state = loaded
        }
    }

    func setFeaturedClub(_ id: UUID) {
        guard state.featuredClubID != id else { return }
        state.featuredClubID = id
        persist()
    }

    func updateProgress(clubID: UUID, chapter: Int, page: Int) {
        mutateMember(clubID: clubID) { member in
            member.chapter = max(1, chapter)
            member.page = max(1, page)
            member.finished = false
        }
    }

    func markFinished(clubID: UUID) {
        mutateMember(clubID: clubID) { member in
            member.finished = true
        }
    }

    func setReaction(clubID: UUID, emoji: String?) {
        mutateMember(clubID: clubID) { member in
            member.reaction = emoji
        }
    }

    func addNomination(clubID: UUID, title: String, author: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAuthor = author.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        mutateClub(clubID) { club in
            club.nominations.insert(
                Nomination(
                    id: UUID(),
                    title: trimmedTitle,
                    author: trimmedAuthor.isEmpty ? "Unknown author" : trimmedAuthor,
                    nominatedBy: state.currentUserName
                ),
                at: 0
            )
        }
    }

    @discardableResult
    func createClub(name: String, title: String, author: String) -> BookClub? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !trimmedTitle.isEmpty else { return nil }

        let club = BookClub(
            id: UUID(),
            name: trimmedName,
            inviteCode: Self.makeInviteCode(from: trimmedName),
            book: Book(
                title: trimmedTitle,
                author: author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Unknown author" : author.trimmingCharacters(in: .whitespacesAndNewlines),
                coverStyle: .custom
            ),
            members: [
                MemberProgress(
                    id: state.currentUserID,
                    name: state.currentUserName,
                    initials: String(state.currentUserName.prefix(1)).uppercased(),
                    hue: 0.78,
                    chapter: 1,
                    page: 1,
                    finished: false,
                    reaction: nil
                )
            ],
            nominations: [],
            isJoined: true,
            updatedAt: Date()
        )
        state.clubs.insert(club, at: 0)
        state.featuredClubID = club.id
        persist()
        return club
    }

    @discardableResult
    func joinClub(inviteCode: String) -> BookClub? {
        guard var club = state.club(inviteCode: inviteCode) else { return nil }
        if club.isJoined {
            state.featuredClubID = club.id
            persist()
            return club
        }
        if club.member(id: state.currentUserID) == nil {
            club.members.insert(
                MemberProgress(
                    id: state.currentUserID,
                    name: state.currentUserName,
                    initials: String(state.currentUserName.prefix(1)).uppercased(),
                    hue: 0.78,
                    chapter: 1,
                    page: 1,
                    finished: false,
                    reaction: nil
                ),
                at: 0
            )
        }
        club.isJoined = true
        club.updatedAt = Date()
        replace(club)
        state.featuredClubID = club.id
        persist()
        return club
    }

    private func mutateMember(clubID: UUID, update: (inout MemberProgress) -> Void) {
        mutateClub(clubID) { club in
            guard let index = club.members.firstIndex(where: { $0.id == state.currentUserID }) else { return }
            update(&club.members[index])
        }
    }

    private func mutateClub(_ clubID: UUID, update: (inout BookClub) -> Void) {
        guard var club = state.club(id: clubID) else { return }
        update(&club)
        club.updatedAt = Date()
        replace(club)
        persist()
    }

    private func replace(_ club: BookClub) {
        guard let index = state.clubs.firstIndex(where: { $0.id == club.id }) else { return }
        state.clubs[index] = club
    }

    private func persist(reloadWidgets: Bool = true) {
        do {
            let data = try encoder.encode(state)
            defaults.set(data, forKey: Self.storageKey)
            defaults.synchronize()
        } catch {
            assertionFailure("Failed to persist Circle state: \(error)")
        }
        if reloadWidgets {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    private static func load(from defaults: UserDefaults, decoder: JSONDecoder) -> CircleState? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        return try? decoder.decode(CircleState.self, from: data)
    }

    private static func makeInviteCode(from name: String) -> String {
        let letters = name.uppercased().filter(\.isLetter)
        let prefix = String(letters.prefix(6))
        let suffix = String(Int.random(in: 100...999))
        return (prefix.isEmpty ? "CIRCLE" : prefix) + suffix
    }
}

enum CircleDeepLink {
    static func url(for clubID: UUID) -> URL {
        URL(string: "circle://club/\(clubID.uuidString)")!
    }

    static func clubID(from url: URL) -> UUID? {
        guard url.scheme == "circle" else { return nil }
        if url.host == "club" {
            return UUID(uuidString: url.lastPathComponent)
        }
        let parts = url.path.split(separator: "/").map(String.init)
        if parts.count >= 2, parts[0] == "club" {
            return UUID(uuidString: parts[1])
        }
        return nil
    }
}
