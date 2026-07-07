//
//  MSHTileStripView.swift
//  MahjongSessionHub
//
//  A horizontal row of MSHTileView instances — used for hands, combos and thumbnails.
//

import UIKit

final class MSHTileStripView: UIView {

    /// Fixed height per tile. Width is derived from the tile aspect ratio.
    var tileHeight: CGFloat = 56 {
        didSet { setNeedsLayout(); invalidateIntrinsicContentSize() }
    }

    /// Spacing between tiles.
    var tileSpacing: CGFloat = 6 {
        didSet { setNeedsLayout(); invalidateIntrinsicContentSize() }
    }

    /// When true, overlapping tiles fan slightly (used for the hero hand).
    var overlaps: Bool = false {
        didSet { setNeedsLayout() }
    }

    /// When true, tapping a tile toggles a highlighted "lift" — used for playful
    /// interaction on the hero hand. Callback fires with the tapped tile + index.
    var isInteractive: Bool = false {
        didSet { mshUpdateInteraction() }
    }

    /// Invoked when an interactive tile is tapped.
    var onTileTapped: ((MSHTile, Int) -> Void)?

    private var tapRecognizer: UITapGestureRecognizer?

    private(set) var tileViews: [MSHTileView] = []

    var tiles: [MSHTile] = [] {
        didSet { mshRebuild() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    private func mshRebuild() {
        tileViews.forEach { $0.removeFromSuperview() }
        tileViews = tiles.map { tile in
            let v = MSHTileView(tile: tile)
            v.isUserInteractionEnabled = false
            addSubview(v)
            return v
        }
        setNeedsLayout()
        invalidateIntrinsicContentSize()
    }

    private func mshUpdateInteraction() {
        if isInteractive {
            guard tapRecognizer == nil else { return }
            let tap = UITapGestureRecognizer(target: self, action: #selector(mshHandleTap(_:)))
            addGestureRecognizer(tap)
            tapRecognizer = tap
        } else if let tap = tapRecognizer {
            removeGestureRecognizer(tap)
            tapRecognizer = nil
        }
    }

    @objc private func mshHandleTap(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: self)
        // Iterate in reverse so the visually top-most (right-most) tile wins on overlap.
        for (index, view) in tileViews.enumerated().reversed() where view.frame.contains(point) {
            view.isHighlighted.toggle()
            onTileTapped?(tiles[index], index)
            return
        }
    }

    private var tileWidth: CGFloat {
        tileHeight * MSHTileView.aspectRatio
    }

    private var step: CGFloat {
        overlaps ? tileWidth * 0.62 : tileWidth + tileSpacing
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        var x: CGFloat = 0
        let y = (bounds.height - tileHeight) / 2
        for v in tileViews {
            v.frame = CGRect(x: x, y: max(0, y), width: tileWidth, height: tileHeight)
            x += step
        }
    }

    override var intrinsicContentSize: CGSize {
        guard !tileViews.isEmpty else { return CGSize(width: UIView.noIntrinsicMetric, height: tileHeight) }
        let width = step * CGFloat(tileViews.count - 1) + tileWidth
        return CGSize(width: width, height: tileHeight)
    }
}
