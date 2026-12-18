import SwiftUI

struct BookCoverView: View {
    let book: Book
    var cornerRadius: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            ZStack(alignment: .topLeading) {
                coverBackground
                spine
                coverArt(width: width, height: height)
                VStack(alignment: .leading, spacing: height * 0.03) {
                    Spacer(minLength: 0)
                    Text(book.title)
                        .font(.system(size: max(8, width * 0.13), weight: .semibold, design: .serif))
                        .foregroundStyle(.white)
                        .lineLimit(4)
                        .minimumScaleFactor(0.6)
                    Text(book.author.uppercased())
                        .font(.system(size: max(6, width * 0.08), weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                }
                .padding(width * 0.1)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.18), lineWidth: 0.5)
            )
        }
        .aspectRatio(2 / 3, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cover of \(book.title)")
        .accessibilityAddTraits(.isImage)
    }

    @ViewBuilder
    private var coverBackground: some View {
        switch book.coverStyle {
        case .evelynHugo:
            LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.45, blue: 0.22),
                    Color(red: 0.78, green: 0.18, blue: 0.16),
                    Color(red: 0.55, green: 0.10, blue: 0.14)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .tomorrow:
            LinearGradient(
                colors: [
                    Color(red: 0.18, green: 0.38, blue: 0.62),
                    Color(red: 0.10, green: 0.22, blue: 0.42)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .klara:
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.78, blue: 0.32),
                    Color(red: 0.93, green: 0.52, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .custom:
            LinearGradient(
                colors: [
                    Color(red: 0.36, green: 0.42, blue: 0.55),
                    Color(red: 0.20, green: 0.24, blue: 0.34)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var spine: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(.black.opacity(0.18))
                .frame(width: 5)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func coverArt(width: CGFloat, height: CGFloat) -> some View {
        switch book.coverStyle {
        case .evelynHugo:
            Circle()
                .fill(Color(red: 0.98, green: 0.82, blue: 0.45).opacity(0.9))
                .frame(width: width * 0.42, height: width * 0.42)
                .offset(x: width * 0.42, y: height * 0.10)
            Circle()
                .stroke(Color.white.opacity(0.35), lineWidth: 1.5)
                .frame(width: width * 0.55, height: width * 0.55)
                .offset(x: width * 0.28, y: height * 0.18)
        case .tomorrow:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white.opacity(0.16))
                .frame(width: width * 0.46, height: height * 0.18)
                .offset(x: width * 0.28, y: height * 0.16)
        case .klara:
            Circle()
                .fill(Color.white.opacity(0.55))
                .frame(width: width * 0.38, height: width * 0.38)
                .offset(x: width * 0.46, y: height * 0.12)
        case .custom:
            Image(systemName: "book.closed.fill")
                .font(.system(size: width * 0.28))
                .foregroundStyle(.white.opacity(0.28))
                .offset(x: width * 0.52, y: height * 0.12)
        }
    }
}

struct MemberAvatar: View {
    let member: MemberProgress
    var size: CGFloat = 28

    var body: some View {
        Text(member.initials)
            .font(.system(size: size * 0.42, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                Circle().fill(Color(hue: member.hue, saturation: 0.55, brightness: 0.78))
            )
            .accessibilityHidden(true)
    }
}
