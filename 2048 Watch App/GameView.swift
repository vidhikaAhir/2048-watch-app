// GameView.swift
// 2048 for watchOS

import SwiftUI
import WatchKit

struct GameView: View {
    @StateObject private var vm = GameViewModel()
    @State private var crownValue: Double = 0

    private let gridSpacing: CGFloat = 4

    var body: some View {
        VStack(spacing: 6) {
            header
            gridView
                .overlay(gameOverOverlay)
        }
        .focusable(true)
        .digitalCrownRotation($crownValue, from: 0, through: 1000, by: 1, sensitivity: .medium, isContinuous: true, isHapticFeedbackEnabled: true)
        .onChange(of: crownValue) { new in
            // Each tick cycles direction
            vm.cycleDirection(forward: true)
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation { vm.performMove() } }
        .gesture(swipeGestures)
        .padding(6)
    }

    private var header: some View {
        HStack {
            Image(systemName: vm.selectedDirection.symbolName)
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text("Score: \(vm.score)")
                    .font(.system(.caption2, design: .rounded))
                Text("Best: \(vm.highScore)")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Restart") { withAnimation { vm.restart() } }
                .buttonStyle(.bordered)
                .font(.system(.caption2))
                .padding(.leading, 4)
        }
    }

    private var gridView: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let tileSize = (side - gridSpacing * 3) / 4
            VStack(spacing: gridSpacing) {
                ForEach(0..<4, id: \.self) { r in
                    HStack(spacing: gridSpacing) {
                        ForEach(0..<4, id: \.self) { c in
                            let value = vm.grid[r][c]
                            let merged = vm.mergedPositions.contains(Position(row: r, col: c))
                            TileView(value: value, isMerged: merged)
                                .frame(width: tileSize, height: tileSize)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
            }
            .frame(width: side, height: side, alignment: .center)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.gray.opacity(0.25))
            )
        }
    }

    private var gameOverOverlay: some View {
        Group {
            if vm.isGameOver {
                ZStack {
                    Color.black.opacity(0.4)
                    VStack(spacing: 8) {
                        Text("Game Over")
                            .font(.system(.headline, design: .rounded))
                        Button("Try Again") { withAnimation { vm.restart() } }
                            .buttonStyle(.borderedProminent)
                    }
                }
            } else if vm.didWin {
                VStack { Spacer() }
                    .overlay(alignment: .top) {
                        Text("2048! Keep going…")
                            .font(.system(.caption2, design: .rounded))
                            .padding(6)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .padding(.top, 4)
                    }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: vm.isGameOver)
        .animation(.easeInOut(duration: 0.2), value: vm.didWin)
    }

    private var swipeGestures: some Gesture {
        let minDistance: CGFloat = 10
        return DragGesture(minimumDistance: minDistance)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                if abs(dx) > abs(dy) {
                    vm.selectedDirection = dx > 0 ? .right : .left
                } else {
                    vm.selectedDirection = dy > 0 ? .down : .up
                }
                withAnimation { vm.performMove() }
            }
    }
}

#Preview {
    GameView()
}
