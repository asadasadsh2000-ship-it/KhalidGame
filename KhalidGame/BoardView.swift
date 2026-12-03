import UIKit

class BoardView: UIView {
    private var tiles: [[TileView?]] = []
    private var selected: Position?
    var model = Board()
    var onScore: ((Int) -> Void)?
    private(set) var score = 0

    private var cellSize: CGFloat = 0

    override func layoutSubviews() {
        super.layoutSubviews()
        cellSize = min(bounds.width / CGFloat(Board.cols), bounds.height / CGFloat(Board.rows))
        if tiles.isEmpty { buildTiles() }
        layoutTiles()
    }

    private func buildTiles() {
        tiles = Array(repeating: Array(repeating: nil, count: Board.cols), count: Board.rows)
        for r in 0..<Board.rows {
            for c in 0..<Board.cols {
                let t = TileView()
                t.position = Position(r: r, c: c)
                let tap = UITapGestureRecognizer(target: self, action: #selector(tileTapped(_:)))
                t.addGestureRecognizer(tap)
                t.isUserInteractionEnabled = true
                addSubview(t)
                tiles[r][c] = t
            }
        }
        refreshFromModel()
    }

    private func layoutTiles() {
        let offsetX = (bounds.width - cellSize * CGFloat(Board.cols)) / 2
        let offsetY = (bounds.height - cellSize * CGFloat(Board.rows)) / 2
        for r in 0..<Board.rows {
            for c in 0..<Board.cols {
                guard let t = tiles[r][c] else { continue }
                t.frame = CGRect(
                    x: offsetX + CGFloat(c) * cellSize + 2,
                    y: offsetY + CGFloat(r) * cellSize + 2,
                    width: cellSize - 4,
                    height: cellSize - 4
                )
            }
        }
    }

    private func refreshFromModel() {
        for r in 0..<Board.rows {
            for c in 0..<Board.cols {
                if let type = model.grid[r][c] {
                    tiles[r][c]?.configure(with: type)
                    tiles[r][c]?.isHidden = false
                } else {
                    tiles[r][c]?.isHidden = true
                }
            }
        }
        highlightSelected()
    }

    private func highlightSelected() {
        for r in 0..<Board.rows {
            for c in 0..<Board.cols {
                let isSel = selected == Position(r: r, c: c)
                tiles[r][c]?.layer.borderColor = isSel ? UIColor.white.cgColor : UIColor.white.withAlphaComponent(0.3).cgColor
                tiles[r][c]?.layer.borderWidth = isSel ? 4 : 2
            }
        }
    }

    @objc private func tileTapped(_ g: UITapGestureRecognizer) {
        guard let tv = g.view as? TileView else { return }
        let p = tv.position
        if let s = selected {
            if model.areAdjacent(s, p) {
                trySwap(s, p)
                selected = nil
            } else if s == p {
                selected = nil
            } else {
                selected = p
            }
        } else {
            selected = p
        }
        highlightSelected()
    }

    private func trySwap(_ a: Position, _ b: Position) {
        model.swap(a, b)
        if model.findMatches().isEmpty {
            model.swap(a, b) // откат
            animateShake(a); animateShake(b)
        } else {
            resolveMatches()
        }
        refreshFromModel()
    }

    private func resolveMatches() {
        var matched = model.findMatches()
        while !matched.isEmpty {
            score += matched.count * 10
            onScore?(score)
            model.removeAllMatches()
            model.collapseAndRefill()
            refreshFromModel()
            matched = model.findMatches()
        }
    }

    private func animateShake(_ p: Position) {
        guard let t = tiles[p.r][p.c] else { return }
        let anim = CAKeyframeAnimation(keyPath: "transform.translation.x")
        anim.values = [-6, 6, -4, 4, 0]
        anim.duration = 0.25
        t.layer.add(anim, forKey: "shake")
    }
}