import WidgetKit
import SwiftUI

struct BookClubEntry: TimelineEntry {
    let date: Date
    let club: BookClub?
}

struct BookClubProvider: TimelineProvider {
    func placeholder(in context: Context) -> BookClubEntry {
        BookClubEntry(date: Date(), club: CircleSeed.evelynClub())
    }

    func getSnapshot(in context: Context, completion: @escaping (BookClubEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BookClubEntry>) -> Void) {
        let entry = currentEntry()
        completion(Timeline(entries: [entry], policy: .never))
    }

    private func currentEntry() -> BookClubEntry {
        let store = CircleStore()
        return BookClubEntry(date: Date(), club: store.featuredClub)
    }
}

struct BookClubWidget: Widget {
    let kind = "BookClubWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BookClubProvider()) { entry in
            BookClubWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color.white
                }
        }
        .configurationDisplayName("Book Club")
        .description("See the current book and friends’ progress at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct BookClubWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BookClubEntry

    var body: some View {
        Group {
            if let club = entry.club {
                switch family {
                case .systemSmall:
                    SmallBookClubView(club: club)
                default:
                    MediumBookClubView(club: club)
                }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Book Club", systemImage: "book.fill")
                        .font(.caption.weight(.semibold))
                    Text("Open Circle to join a club.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
        .widgetURL(entry.club.map { CircleDeepLink.url(for: $0.id) })
    }
}

private struct SmallBookClubView: View {
    let club: BookClub

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: "book.fill")
                    .font(.caption2)
                Text("Book Club")
                    .font(.caption2.weight(.semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(.secondary)

            HStack(alignment: .top, spacing: 8) {
                BookCoverView(book: club.book, cornerRadius: 5)
                    .frame(width: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Currently Reading")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(club.book.title)
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(4)
                        .minimumScaleFactor(0.75)
                    Text(club.book.author)
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)

            ForEach(club.members.prefix(2)) { member in
                HStack(spacing: 4) {
                    Text(member.name)
                        .font(.system(size: 10, weight: .medium))
                    Spacer(minLength: 0)
                    Text(member.finished ? "Done" : "Ch \(member.chapter)")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    if let reaction = member.reaction {
                        Text(reaction)
                            .font(.system(size: 10))
                    }
                }
            }

            Text(updatedLabel(club.updatedAt))
                .font(.system(size: 9))
                .foregroundStyle(.tertiary)
        }
    }
}

private struct MediumBookClubView: View {
    let club: BookClub

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: "book.fill")
                    .font(.caption2)
                Text("Book Club")
                    .font(.caption.weight(.semibold))
                Spacer()
            }
            .foregroundStyle(.primary)

            HStack(alignment: .top, spacing: 10) {
                BookCoverView(book: club.book, cornerRadius: 7)
                    .frame(width: 64)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Currently Reading")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                    Text(club.book.title)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text(club.book.author)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Text("Friends’ Progress")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .padding(.top, 1)

                    ForEach(club.members.prefix(4)) { member in
                        HStack(spacing: 5) {
                            MemberAvatar(member: member, size: 14)
                            Text(member.name)
                                .font(.system(size: 11, weight: .medium))
                                .frame(width: 46, alignment: .leading)
                                .lineLimit(1)
                            Text(member.finished ? "Finished" : member.progressLabel)
                                .font(.system(size: 10))
                                .foregroundStyle(member.finished ? .green : .secondary)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                            if let reaction = member.reaction {
                                Text(reaction)
                                    .font(.system(size: 11))
                            }
                        }
                    }
                }
            }

            Text(updatedLabel(club.updatedAt))
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
    }
}

private func updatedLabel(_ date: Date) -> String {
    let seconds = Date().timeIntervalSince(date)
    if seconds < 90 {
        return "Updated just now"
    }
    let formatter = RelativeDateTimeFormatter()
    formatter.unitsStyle = .short
    return "Updated \(formatter.localizedString(for: date, relativeTo: Date()))"
}
