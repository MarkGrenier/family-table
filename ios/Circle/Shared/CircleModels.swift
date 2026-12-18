import Foundation

enum CoverStyle: String, Codable, Hashable {
    case evelynHugo
    case tomorrow
    case klara
    case custom
}

struct Book: Codable, Hashable {
    var title: String
    var author: String
    var coverStyle: CoverStyle
}

struct MemberProgress: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var initials: String
    var hue: Double
    var chapter: Int
    var page: Int
    var finished: Bool
    var reaction: String?

    var progressLabel: String {
        if finished {
            return "Finished"
        }
        return "Chapter \(chapter) · p. \(page)"
    }
}

struct Nomination: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var author: String
    var nominatedBy: String
}

struct BookClub: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var inviteCode: String
    var book: Book
    var members: [MemberProgress]
    var nominations: [Nomination]
    var isJoined: Bool
    var updatedAt: Date

    var joinedMembers: [MemberProgress] {
        members
    }

    func member(id: UUID) -> MemberProgress? {
        members.first { $0.id == id }
    }
}

struct CircleState: Codable, Hashable {
    var currentUserID: UUID
    var currentUserName: String
    var featuredClubID: UUID
    var clubs: [BookClub]

    var joinedClubs: [BookClub] {
        clubs.filter(\.isJoined)
    }

    var joinableClubs: [BookClub] {
        clubs.filter { !$0.isJoined }
    }

    func club(id: UUID) -> BookClub? {
        clubs.first { $0.id == id }
    }

    func club(inviteCode: String) -> BookClub? {
        let needle = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return clubs.first { $0.inviteCode.uppercased() == needle }
    }
}

enum SeedIDs {
    static let sophie = UUID(uuidString: "AAAAAAAA-0001-4000-8000-000000000001")!
    static let liam = UUID(uuidString: "AAAAAAAA-0001-4000-8000-000000000002")!
    static let maya = UUID(uuidString: "AAAAAAAA-0001-4000-8000-000000000003")!
    static let jordan = UUID(uuidString: "AAAAAAAA-0001-4000-8000-000000000004")!
    static let riley = UUID(uuidString: "AAAAAAAA-0001-4000-8000-000000000005")!
    static let owen = UUID(uuidString: "AAAAAAAA-0001-4000-8000-000000000006")!

    static let evelynClub = UUID(uuidString: "BBBBBBBB-0001-4000-8000-000000000001")!
    static let sundayClub = UUID(uuidString: "BBBBBBBB-0001-4000-8000-000000000002")!
    static let nightClub = UUID(uuidString: "BBBBBBBB-0001-4000-8000-000000000003")!
}

enum CircleSeed {
    static func makeState() -> CircleState {
        CircleState(
            currentUserID: SeedIDs.sophie,
            currentUserName: "Sophie",
            featuredClubID: SeedIDs.evelynClub,
            clubs: [evelynClub(), sundayClub(), nightClub()]
        )
    }

    static func evelynClub() -> BookClub {
        BookClub(
            id: SeedIDs.evelynClub,
            name: "Evelyn Hugo Book Club",
            inviteCode: "EVELYN",
            book: Book(
                title: "The Seven Husbands of Evelyn Hugo",
                author: "Taylor Jenkins Reid",
                coverStyle: .evelynHugo
            ),
            members: [
                MemberProgress(id: SeedIDs.sophie, name: "Sophie", initials: "S", hue: 0.78, chapter: 7, page: 142, finished: false, reaction: "💜"),
                MemberProgress(id: SeedIDs.liam, name: "Liam", initials: "L", hue: 0.08, chapter: 6, page: 118, finished: false, reaction: "🔥"),
                MemberProgress(id: SeedIDs.maya, name: "Maya", initials: "M", hue: 0.92, chapter: 5, page: 89, finished: false, reaction: "✨"),
                MemberProgress(id: SeedIDs.jordan, name: "Jordan", initials: "J", hue: 0.33, chapter: 4, page: 67, finished: false, reaction: "🍃")
            ],
            nominations: [
                Nomination(id: UUID(uuidString: "CCCCCCCC-0001-4000-8000-000000000001")!, title: "Daisy Jones & The Six", author: "Taylor Jenkins Reid", nominatedBy: "Maya")
            ],
            isJoined: true,
            updatedAt: Date()
        )
    }

    static func sundayClub() -> BookClub {
        BookClub(
            id: SeedIDs.sundayClub,
            name: "Sunday Paperbacks",
            inviteCode: "SUNDAY",
            book: Book(
                title: "Tomorrow, and Tomorrow, and Tomorrow",
                author: "Gabrielle Zevin",
                coverStyle: .tomorrow
            ),
            members: [
                MemberProgress(id: SeedIDs.sophie, name: "Sophie", initials: "S", hue: 0.78, chapter: 3, page: 54, finished: false, reaction: "📖"),
                MemberProgress(id: SeedIDs.riley, name: "Riley", initials: "R", hue: 0.58, chapter: 4, page: 81, finished: false, reaction: "💛"),
                MemberProgress(id: SeedIDs.owen, name: "Owen", initials: "O", hue: 0.14, chapter: 2, page: 33, finished: false, reaction: nil)
            ],
            nominations: [],
            isJoined: true,
            updatedAt: Date()
        )
    }

    static func nightClub() -> BookClub {
        BookClub(
            id: SeedIDs.nightClub,
            name: "Nightstand Club",
            inviteCode: "NIGHTREAD",
            book: Book(
                title: "Klara and the Sun",
                author: "Kazuo Ishiguro",
                coverStyle: .klara
            ),
            members: [
                MemberProgress(id: SeedIDs.riley, name: "Riley", initials: "R", hue: 0.58, chapter: 8, page: 160, finished: false, reaction: "☀️"),
                MemberProgress(id: SeedIDs.owen, name: "Owen", initials: "O", hue: 0.14, chapter: 7, page: 141, finished: false, reaction: nil)
            ],
            nominations: [],
            isJoined: false,
            updatedAt: Date()
        )
    }
}
