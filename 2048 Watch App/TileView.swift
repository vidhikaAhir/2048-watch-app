// TileView.swift
// 2048 for watchOS

import SwiftUI

struct TileView: View {
    let value: Int
    let isMerged: Bool

    private var text: String { value == 0 ? "" : "\(value)" }

    private func background(for value: Int) -> Color {
        switch value {
        case 0: return Color(white: 0.2, opacity: 0.2)
        case 2: return Color("Tile2", bundle: .main, default: Color(red: 0.93, green: 0.89, blue: 0.85))
        case 4: return Color("Tile4", bundle: .main, default: Color(red: 0.93, green: 0.88, blue: 0.78))
        case 8: return Color.orange
        case 16: return Color(red: 0.97, green: 0.58, blue: 0.39)
        case 32: return Color(red: 0.96, green: 0.49, blue: 0.37)
        case 64: return Color(red: 0.96, green: 0.37, blue: 0.23)
        case 128: return Color(red: 0.93, green: 0.81, blue: 0.45)
        case 256: return Color(red: 0.93, green: 0.80, blue: 0.38)
        case 512: return Color(red: 0.93, green: 0.78, blue: 0.31)
        case 1024: return Color(red: 0.93, green: 0.76, blue: 0.25)
        case 2048: return Color(red: 0.93, green: 0.74, blue: 0.19)
        default: return Color(red: 0.20, green: 0.20, blue: 0.20)
        }
    }

    private func textColor(for value: Int) -> Color {
        switch value {
        case 2, 4: return Color.black.opacity(0.8)
        default: return Color.white
        }
    }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: size * 0.12, style: .continuous)
                    .fill(background(for: value))
                Text(text)
                    .font(.system(size: size * 0.36, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.4)
                    .foregroundStyle(textColor(for: value))
                    .shadow(color: .black.opacity(0.2), radius: 0.5, x: 0, y: 0.5)
                    .opacity(value == 0 ? 0 : 1)
            }
            .scaleEffect(isMerged ? 1.08 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isMerged)
        }
    }
}

#Preview {
    Group {
        TileView(value: 2, isMerged: false)
        TileView(value: 128, isMerged: true)
    }
    .frame(width: 40, height: 40)
}
