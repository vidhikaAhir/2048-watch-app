// GameLogic.swift
// 2048 for watchOS

import Foundation

public enum Direction: Int, CaseIterable, Identifiable {
    case up = 0, right, down, left
    public var id: Int { rawValue }

    public var symbolName: String {
        switch self {
        case .up: return "arrow.up"
        case .right: return "arrow.right"
        case .down: return "arrow.down"
        case .left: return "arrow.left"
        }
    }
}

public struct Position: Hashable {
    public let row: Int
    public let col: Int
    public init(row: Int, col: Int) {
        self.row = row
        self.col = col
    }
}

public struct GameLogic {
    public let size: Int = 4
    public private(set) var grid: [[Int]]
    public private(set) var score: Int

    public init() {
        self.grid = Array(repeating: Array(repeating: 0, count: size), count: size)
        self.score = 0
        reset()
    }

    public mutating func reset() {
        score = 0
        grid = Array(repeating: Array(repeating: 0, count: size), count: size)
        _ = spawnNewTile()
        _ = spawnNewTile()
    }

    // Returns: moved, mergedPositions, won
    public mutating func move(_ direction: Direction) -> (moved: Bool, merged: Set<Position>, won: Bool) {
        var movedAny = false
        var mergedPositions = Set<Position>()
        var totalGained = 0

        for index in 0..<size {
            let original = line(at: index, direction: direction)
            let (newLine, gained, mergedIndices) = compressAndMerge(line: original)
            totalGained += gained
            if newLine != original { movedAny = true }
            setLine(newLine, at: index, direction: direction)
            // Map merged indices to grid positions in this direction
            for m in mergedIndices {
                if let pos = map(lineIndex: m, at: index, direction: direction) {
                    mergedPositions.insert(pos)
                }
            }
        }

        if movedAny {
            score += totalGained
            _ = spawnNewTile()
        }

        let didWin = contains2048()
        return (movedAny, mergedPositions, didWin)
    }

    public func isGameOver() -> Bool {
        if hasEmptyCell() { return false }
        // Check if any move changes the grid
        for dir in Direction.allCases {
            for index in 0..<size {
                let original = line(at: index, direction: dir)
                let (newLine, _, _) = compressAndMerge(line: original)
                if newLine != original { return false }
            }
        }
        return true
    }

    // MARK: - Internal helpers

    @discardableResult
    public mutating func spawnNewTile() -> Bool {
        let empties = emptyPositions()
        guard !empties.isEmpty else { return false }
        let choice = empties.randomElement()!
        // 90% chance of 2, 10% chance of 4
        grid[choice.row][choice.col] = (Int.random(in: 0..<10) == 0) ? 4 : 2
        return true
    }

    private func emptyPositions() -> [Position] {
        var result: [Position] = []
        for r in 0..<size {
            for c in 0..<size {
                if grid[r][c] == 0 { result.append(Position(row: r, col: c)) }
            }
        }
        return result
    }

    private func hasEmptyCell() -> Bool {
        for r in 0..<size { if grid[r].contains(0) { return true } }
        return false
    }

    private func contains2048() -> Bool {
        for r in 0..<size { if grid[r].contains(where: { $0 >= 2048 }) { return true } }
        return false
    }

    // Extract a row/column in the order it will be merged for given direction
    private func line(at index: Int, direction: Direction) -> [Int] {
        switch direction {
        case .left:
            return grid[index]
        case .right:
            return Array(grid[index].reversed())
        case .up:
            return (0..<size).map { grid[$0][index] }
        case .down:
            return Array((0..<size).map { grid[$0][index] }.reversed())
        }
    }

    private mutating func setLine(_ newLine: [Int], at index: Int, direction: Direction) {
        switch direction {
        case .left:
            grid[index] = newLine
        case .right:
            grid[index] = Array(newLine.reversed())
        case .up:
            for r in 0..<size { grid[r][index] = newLine[r] }
        case .down:
            let rev = Array(newLine.reversed())
            for (r, v) in rev.enumerated() { grid[r][index] = v }
        }
    }

    private func map(lineIndex: Int, at index: Int, direction: Direction) -> Position? {
        switch direction {
        case .left:
            return Position(row: index, col: lineIndex)
        case .right:
            return Position(row: index, col: size - 1 - lineIndex)
        case .up:
            return Position(row: lineIndex, col: index)
        case .down:
            return Position(row: size - 1 - lineIndex, col: index)
        }
    }

    // Returns the merged line, score gained, and indices in the resulting line where merges occurred
    private func compressAndMerge(line: [Int]) -> (result: [Int], gained: Int, mergedIndices: [Int]) {
        let nonZero = line.filter { $0 != 0 }
        var result: [Int] = []
        var gained = 0
        var mergedIndices: [Int] = []
        var i = 0
        while i < nonZero.count {
            if i + 1 < nonZero.count && nonZero[i] == nonZero[i + 1] {
                let merged = nonZero[i] * 2
                result.append(merged)
                gained += merged
                mergedIndices.append(result.count - 1)
                i += 2 // skip the next to avoid double merge
            } else {
                result.append(nonZero[i])
                i += 1
            }
        }
        // pad with zeros
        while result.count < size { result.append(0) }
        return (result, gained, mergedIndices)
    }
}
