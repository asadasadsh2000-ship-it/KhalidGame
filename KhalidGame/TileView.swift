import UIKit

class TileView: UIView {
    let label = UILabel()
    var position: Position = Position(r: 0, c: 0)

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 10
        layer.borderWidth = 2
        layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 34)
        label.adjustsFontSizeToFitWidth = true
        addSubview(label)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        label.frame = bounds
    }

    func configure(with type: TileType) {
        label.text = type.emoji
        backgroundColor = colorFor(type).withAlphaComponent(0.85)
    }

    private func colorFor(_ t: TileType) -> UIColor {
        switch t {
        case .red: return .systemRed
        case .blue: return .systemBlue
        case .green: return .systemGreen
        case .yellow: return .systemYellow
        case .purple: return .systemPurple
        }
    }
}