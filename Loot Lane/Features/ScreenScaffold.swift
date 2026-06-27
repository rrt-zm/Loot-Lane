import SwiftUI

struct ScreenScaffold<Content: View>: View {
    let title: String
    let glyph: String
    let onClose: () -> Void
    let content: () -> Content

    init(title: String, glyph: String, onClose: @escaping () -> Void, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.glyph = glyph
        self.onClose = onClose
        self.content = content
    }

    var body: some View {
        ZStack {
            DungeonBackdrop(palette: Theme.palette, animated: false)
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Theme.palette.parchment)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Theme.palette.panel))
                    }
                    Image(systemName: glyph).font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.palette.torch)
                    Text(title.uppercased())
                        .font(.heading(17))
                        .tracking(2)
                        .foregroundStyle(Theme.palette.parchment)
                    Spacer()
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.top, 14)
                .padding(.bottom, 10)

                content()
            }
        }
    }
}
