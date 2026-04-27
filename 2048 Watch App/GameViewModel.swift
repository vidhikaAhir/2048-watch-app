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
        mergedPositions = result.merged
        if result.moved {
            WKInterfaceDevice.current().play(.click)
        }
        grid = logic.grid
        score = logic.score
        didWin = result.won || didWin
        updateHighScoreIfNeeded()
        updateGameStateFlags()
        // Clear highlights after short delay for merge animation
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
}
