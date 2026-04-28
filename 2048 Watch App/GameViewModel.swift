// GameViewModel.swift
// 2048 for watchOS

import Foundation
import SwiftUI
import Combine
import WatchKit

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var grid: [[Int]] = []
    @Published private(set) var score: Int = 0
    @Published private(set) var highScore: Int = UserDefaults.standard.integer(forKey: "HighScore")
    @Published var selectedDirection: Direction = .up
    @Published var mergedPositions: Set<Position> = []
    @Published var movementDeltas: [Position: (dr: Int, dc: Int)] = [:]
    @Published var didWin: Bool = false
    @Published var isGameOver: Bool = false

    private var logic = GameLogic()

    init() {
        grid = logic.grid
        score = logic.score
        updateGameStateFlags()
    }

    func restart() {
        logic.reset()
        grid = logic.grid
        score = logic.score
        didWin = false
        isGameOver = false
        mergedPositions = []
    }

    func cycleDirection(forward: Bool) {
        let all = Direction.allCases
        if let idx = all.firstIndex(of: selectedDirection) {
            let next = (idx + (forward ? 1 : all.count - 1)) % all.count
            selectedDirection = all[next]
        }
    }

    func performMove() {
        let before = logic.grid
        let result = logic.move(selectedDirection)

        // Compute movement deltas for animation relative to cell positions
        let deltas = computeMoveDeltas(from: before, direction: selectedDirection)
        movementDeltas = deltas

        mergedPositions = result.merged

        // Haptic feedback
        if !result.merged.isEmpty {
            WKInterfaceDevice.current().play(.click)
        }

        grid = logic.grid
        score = logic.score

        let previouslyWon = didWin
        didWin = result.won || didWin

        if didWin && !previouslyWon {
            WKInterfaceDevice.current().play(.success)
        }

        updateHighScoreIfNeeded()
        updateGameStateFlags()

        // Trigger slide animation by clearing deltas on the next run loop
        DispatchQueue.main.async { [weak self] in
            withAnimation(.easeOut(duration: 0.12)) {
                self?.movementDeltas = [:]
            }
        }

        // Clear merge highlights shortly after for pop animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.mergedPositions = []
        }

        // If no change and user attempted move, provide error haptic
        if before == logic.grid {
            WKInterfaceDevice.current().play(.failure)
        }
    }

    private func updateHighScoreIfNeeded() {
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(score, forKey: "HighScore")
        }
    }

    private func updateGameStateFlags() {
        isGameOver = logic.isGameOver()
    }
    
    private func computeMoveDeltas(from before: [[Int]], direction: Direction) -> [Position: (dr: Int, dc: Int)] {
        let size = logic.size
        var deltas: [Position: (dr: Int, dc: Int)] = [:]

        func processLine(get: (Int) -> Int, mapIndexToPos: (Int) -> Position) {
            var items: [(idx: Int, val: Int)] = []
            for i in 0..<size {
                let v = get(i)
                if v != 0 { items.append((i, v)) }
            }
            var write = 0
            var i = 0
            while i < items.count {
                if i + 1 < items.count && items[i].val == items[i + 1].val {
                    let destIdx = write
                    let src1 = items[i].idx
                    let src2 = items[i + 1].idx
                    // choose the farther source for a more visible slide
                    let chosen = abs(src2 - destIdx) >= abs(src1 - destIdx) ? src2 : src1
                    let destPos = mapIndexToPos(destIdx)
                    let srcPos = mapIndexToPos(chosen)
                    let dr = destPos.row - srcPos.row
                    let dc = destPos.col - srcPos.col
                    if dr != 0 || dc != 0 { deltas[destPos] = (dr, dc) }
                    write += 1
                    i += 2
                } else {
                    let destIdx = write
                    let src = items[i].idx
                    let destPos = mapIndexToPos(destIdx)
                    let srcPos = mapIndexToPos(src)
                    let dr = destPos.row - srcPos.row
                    let dc = destPos.col - srcPos.col
                    if dr != 0 || dc != 0 { deltas[destPos] = (dr, dc) }
                    write += 1
                    i += 1
                }
            }
        }

        switch direction {
        case .left:
            for r in 0..<size {
                processLine(get: { c in before[r][c] }, mapIndexToPos: { c in Position(row: r, col: c) })
            }
        case .right:
            for r in 0..<size {
                processLine(get: { c in before[r][size - 1 - c] }, mapIndexToPos: { idx in Position(row: r, col: size - 1 - idx) })
            }
        case .up:
            for c in 0..<size {
                processLine(get: { r in before[r][c] }, mapIndexToPos: { r in Position(row: r, col: c) })
            }
        case .down:
            for c in 0..<size {
                processLine(get: { r in before[size - 1 - r][c] }, mapIndexToPos: { idx in Position(row: size - 1 - idx, col: c) })
            }
        }

        return deltas
    }
}

