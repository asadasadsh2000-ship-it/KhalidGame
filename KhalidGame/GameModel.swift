import Foundation

enum TileType: Int, CaseIterable {
    case red, blue, green, yellow, purple

    var emoji: String {
        switch self {
        case .red: return "🍎"
        case .blue: return "💧"
        case .green: return "🍀"
        case .yellow: return "⭐️"
        case .purple: return "🍇"
        }
    }
}

struct Board {
    static let rows = 8
    static let cols = 8
    var grid: [[TileType?]]

    init() {
        grid = Array(repeating: Array(repeating: nil, count: Board.cols), count: Board.rows)
        fillRandomly()
        while !findMatches().isEmpty {
            removeAllMatches()
            collapseAndRefill()
        }
    }

    mutating func fillRandomly() {
        for r in 0..<Board.rows {
            for c in 0..<Board.cols where grid[r][c] == nil {
                grid[r][c] = TileType.allCases.randomElement()!
            }
        }
    }

    func findMatches() -> Set<Position> {
        var matched = Set<Position>()
        for r in 0..<Board.rows {
            var runStart = 0
            for c in 1...Board.cols {
                let same = c < Board.cols && grid[r][c] != nil && grid[r][c] == grid[r][runStart]
                if !same {
                    if c - runStart >= 3 {
                        for k in runStart..<c { matched.insert(Position(r: r, c: k)) }
                    }
                    runStart = c
                }
            }
        }
        for c in 0..<Board.cols {
            var runStart = 0
            for r in 1...Board.rows {
                let same = r < Board.rows && grid[r][c] != nil && grid[r][c] == grid[runStart][c]
                if !same {
                    if r - runStart >= 3 {
                        for k in runStart..<r { matched.insert(Position(r: k, c: c)) }
                    }
                    runStart = r
                }
            }
        }
        return matched
    }

    mutating func removeAllMatches() {
        let m = findMatches()
        for p in m { grid[p.r][p.c] = nil }
    }

    mutating func collapseAndRefill() {
        for c in 0..<Board.cols {
            var write = Board.rows - 1
            for r in stride(from: Board.rows - 1, through: 0, by: -1) {
                if let v = grid[r][c] {
                    grid[write][c] = v
                    if write != r { grid[r][c] = nil }
                    write -= 1
                }
            }
            while write >= 0 {
                grid[write][c] = TileType.allCases.randomElement()!
                write -= 1
            }
        }
    }

    mutating func swap(_ a: Position, _ b: Position) {
        let tmp = grid[a.r][a.c]
        grid[a.r][a.c] = grid[b.r][b.c]
        grid[b.r][b.c] = tmp
    }

    func areAdjacent(_ a: Position, _ b: Position) -> Bool {
        let dr = abs(a.r - b.r), dc = abs(a.c - b.c)
        return dr + dc == 1
    }
}

struct Position: Hashable {
    let r: Int
    let c: Int
}