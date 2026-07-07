//
//  MSHTileView.swift
//  MahjongSessionHub
//
//  Fully hand-drawn ceramic mahjong tile. No images, no assets — pure Core Graphics.
//  Renders 萬 / 筒 / 索 / 字牌 with ceramic body, thickness, shadow and highlight.
//

import UIKit

final class MSHTileView: UIView {

    var tile: MSHTile? {
        didSet { setNeedsDisplay() }
    }

    /// Highlighted tiles get a brass glow ring (used in the round picker).
    var isHighlighted: Bool = false {
        didSet {
            guard oldValue != isHighlighted else { return }
            mshUpdateHighlight()
        }
    }

    /// The classic mahjong tile aspect ratio (width : height ≈ 3 : 4).
    static let aspectRatio: CGFloat = 3.0 / 4.0

    override init(frame: CGRect) {
        super.init(frame: frame)
        mshCommonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        mshCommonInit()
    }

    convenience init(tile: MSHTile) {
        self.init(frame: .zero)
        self.tile = tile
    }

    private func mshCommonInit() {
        backgroundColor = .clear
        isOpaque = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.28
        layer.shadowRadius = 4
        layer.shadowOffset = CGSize(width: 0, height: 3)
    }

    private func mshUpdateHighlight() {
        UIView.animate(withDuration: 0.18) {
            self.transform = self.isHighlighted
                ? CGAffineTransform(translationX: 0, y: -10).scaledBy(x: 1.06, y: 1.06)
                : .identity
        }
        layer.shadowColor = isHighlighted ? MSHTheme.brass.cgColor : UIColor.black.cgColor
        layer.shadowOpacity = isHighlighted ? 0.9 : 0.28
        layer.shadowRadius = isHighlighted ? 10 : 4
        setNeedsDisplay()
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }

        // Reserve space for the tile "thickness" at the bottom.
        let thickness = rect.height * 0.10
        let faceRect = CGRect(x: rect.minX + 1,
                              y: rect.minY + 1,
                              width: rect.width - 2,
                              height: rect.height - thickness - 1)
        let radius = min(faceRect.width, faceRect.height) * 0.14

        mshDrawTileBody(ctx: ctx, faceRect: faceRect, radius: radius, thickness: thickness)

        // Draw the actual suit content clipped to the face.
        ctx.saveGState()
        let facePath = UIBezierPath(roundedRect: faceRect, cornerRadius: radius)
        facePath.addClip()
        if let tile = tile {
            mshDrawFace(tile, in: faceRect.insetBy(dx: faceRect.width * 0.14,
                                                   dy: faceRect.height * 0.12))
        }
        ctx.restoreGState()

        if isHighlighted {
            let ring = UIBezierPath(roundedRect: faceRect.insetBy(dx: 1, dy: 1), cornerRadius: radius)
            MSHTheme.brass.setStroke()
            ring.lineWidth = 2.5
            ring.stroke()
        }
    }

    private func mshDrawTileBody(ctx: CGContext, faceRect: CGRect, radius: CGFloat, thickness: CGFloat) {
        // 1. Bottom edge (thickness) — jade-ivory side.
        let sideRect = CGRect(x: faceRect.minX,
                              y: faceRect.minY + thickness * 0.5,
                              width: faceRect.width,
                              height: faceRect.height + thickness)
        let sidePath = UIBezierPath(roundedRect: sideRect, cornerRadius: radius)
        let sideGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: [MSHTheme.tileSide.cgColor,
                                               MSHTheme.tileSideDark.cgColor] as CFArray,
                                      locations: [0, 1])!
        ctx.saveGState()
        sidePath.addClip()
        ctx.drawLinearGradient(sideGradient,
                               start: CGPoint(x: sideRect.midX, y: sideRect.minY),
                               end: CGPoint(x: sideRect.midX, y: sideRect.maxY),
                               options: [])
        ctx.restoreGState()

        // 2. White ceramic face with a soft vertical gradient.
        let facePath = UIBezierPath(roundedRect: faceRect, cornerRadius: radius)
        let faceGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: [UIColor.white.cgColor,
                                               MSHTheme.tileFace.cgColor,
                                               MSHTheme.tileFaceShadow.cgColor] as CFArray,
                                      locations: [0, 0.7, 1])!
        ctx.saveGState()
        facePath.addClip()
        ctx.drawLinearGradient(faceGradient,
                               start: CGPoint(x: faceRect.midX, y: faceRect.minY),
                               end: CGPoint(x: faceRect.midX, y: faceRect.maxY),
                               options: [])
        ctx.restoreGState()

        // 3. Glossy top highlight.
        ctx.saveGState()
        facePath.addClip()
        let glossRect = CGRect(x: faceRect.minX, y: faceRect.minY,
                               width: faceRect.width, height: faceRect.height * 0.42)
        let glossPath = UIBezierPath(roundedRect: glossRect, cornerRadius: radius)
        UIColor.white.withAlphaComponent(0.35).setFill()
        glossPath.fill()
        ctx.restoreGState()

        // 4. Inner rim stroke for definition.
        facePath.lineWidth = 1
        MSHTheme.tileFaceShadow.withAlphaComponent(0.8).setStroke()
        facePath.stroke()
    }

    // MARK: - Suit content

    private func mshDrawFace(_ tile: MSHTile, in rect: CGRect) {
        switch tile.suit {
        case .wan:   mshDrawWan(tile.value, in: rect)
        case .tong:  mshDrawTong(tile.value, in: rect)
        case .suo:   mshDrawSuo(tile.value, in: rect)
        case .honor: mshDrawHonor(tile.honor ?? .east, in: rect)
        }
    }

    /// 萬子 — the numeral on top, 萬 character below (red numeral for style).
    private func mshDrawWan(_ value: Int, in rect: CGRect) {
        let numerals = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        let numeral = numerals[min(max(value, 1), 9)]

        let topRect = CGRect(x: rect.minX, y: rect.minY,
                             width: rect.width, height: rect.height * 0.5)
        let botRect = CGRect(x: rect.minX, y: rect.midY,
                             width: rect.width, height: rect.height * 0.5)

        mshDrawText(numeral, in: topRect,
                    font: mshCJKFont(topRect.height * 0.86),
                    color: MSHTheme.vermilion)
        mshDrawText("萬", in: botRect,
                    font: mshCJKFont(botRect.height * 0.78),
                    color: MSHTheme.backgroundDark)
    }

    /// 筒子 — arrangement of concentric ring "coins".
    private func mshDrawTong(_ value: Int, in rect: CGRect) {
        let points = mshLayoutPoints(for: value, in: rect)
        let d = mshDotDiameter(for: value, in: rect)
        for (idx, p) in points.enumerated() {
            let circleRect = CGRect(x: p.x - d / 2, y: p.y - d / 2, width: d, height: d)
            let color = mshTongColor(index: idx, count: value)
            mshDrawCoin(in: circleRect, color: color)
        }
    }

    private func mshDrawCoin(in rect: CGRect, color: UIColor) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        // Outer ring.
        let outer = UIBezierPath(ovalIn: rect)
        color.setFill()
        outer.fill()
        // Inner white gap.
        let innerRect = rect.insetBy(dx: rect.width * 0.22, dy: rect.height * 0.22)
        UIColor.white.setFill()
        UIBezierPath(ovalIn: innerRect).fill()
        // Center dot.
        let coreRect = rect.insetBy(dx: rect.width * 0.36, dy: rect.height * 0.36)
        color.setFill()
        UIBezierPath(ovalIn: coreRect).fill()
        // Subtle outline.
        ctx.setStrokeColor(color.withAlphaComponent(0.9).cgColor)
        ctx.setLineWidth(0.8)
        ctx.strokeEllipse(in: rect)
    }

    private func mshTongColor(index: Int, count: Int) -> UIColor {
        // Mix greens, blues, reds like a real dots tile.
        let palette = [MSHTheme.tableGreen, MSHTheme.vermilion,
                       UIColor(red: 0.16, green: 0.36, blue: 0.62, alpha: 1)]
        return palette[index % palette.count]
    }

    /// 索子 — bamboo sticks. Value 1 draws a stylized bird.
    private func mshDrawSuo(_ value: Int, in rect: CGRect) {
        if value == 1 {
            mshDrawBird(in: rect)
            return
        }
        let points = mshLayoutPoints(for: value, in: rect)
        let stickHeight = mshDotDiameter(for: value, in: rect) * 1.5
        let stickWidth = stickHeight * 0.34
        for p in points {
            let stickRect = CGRect(x: p.x - stickWidth / 2,
                                   y: p.y - stickHeight / 2,
                                   width: stickWidth, height: stickHeight)
            mshDrawBamboo(in: stickRect)
        }
    }

    private func mshDrawBamboo(in rect: CGRect) {
        let green = MSHTheme.tableGreen
        let path = UIBezierPath(roundedRect: rect, cornerRadius: rect.width * 0.4)
        green.setFill()
        path.fill()
        // Two node lines.
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.85).cgColor)
        ctx.setLineWidth(max(1, rect.width * 0.16))
        let y1 = rect.minY + rect.height * 0.36
        let y2 = rect.minY + rect.height * 0.64
        ctx.move(to: CGPoint(x: rect.minX + 1, y: y1))
        ctx.addLine(to: CGPoint(x: rect.maxX - 1, y: y1))
        ctx.move(to: CGPoint(x: rect.minX + 1, y: y2))
        ctx.addLine(to: CGPoint(x: rect.maxX - 1, y: y2))
        ctx.strokePath()
        // Highlight down one side.
        ctx.setStrokeColor(MSHTheme.jade.withAlphaComponent(0.7).cgColor)
        ctx.setLineWidth(max(1, rect.width * 0.14))
        ctx.move(to: CGPoint(x: rect.midX, y: rect.minY + 2))
        ctx.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 2))
        ctx.strokePath()
    }

    /// The 1-索 bird motif — a simple stylized sparrow.
    private func mshDrawBird(in rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let s = min(rect.width, rect.height)

        // Body.
        let body = UIBezierPath(ovalIn: CGRect(x: c.x - s * 0.16, y: c.y - s * 0.05,
                                               width: s * 0.32, height: s * 0.4))
        MSHTheme.tableGreen.setFill()
        body.fill()

        // Wing.
        let wing = UIBezierPath()
        wing.move(to: CGPoint(x: c.x, y: c.y))
        wing.addQuadCurve(to: CGPoint(x: c.x + s * 0.34, y: c.y - s * 0.28),
                          controlPoint: CGPoint(x: c.x + s * 0.34, y: c.y))
        wing.addQuadCurve(to: CGPoint(x: c.x + s * 0.05, y: c.y + s * 0.05),
                          controlPoint: CGPoint(x: c.x + s * 0.14, y: c.y - s * 0.05))
        MSHTheme.vermilion.setFill()
        wing.fill()

        // Head.
        let head = UIBezierPath(ovalIn: CGRect(x: c.x - s * 0.1, y: c.y - s * 0.26,
                                               width: s * 0.2, height: s * 0.2))
        MSHTheme.tableGreen.setFill()
        head.fill()

        // Beak.
        let beak = UIBezierPath()
        beak.move(to: CGPoint(x: c.x, y: c.y - s * 0.24))
        beak.addLine(to: CGPoint(x: c.x - s * 0.18, y: c.y - s * 0.3))
        beak.addLine(to: CGPoint(x: c.x, y: c.y - s * 0.16))
        beak.close()
        MSHTheme.brass.setFill()
        beak.fill()

        // Tail feathers.
        ctx.setStrokeColor(MSHTheme.tableGreen.cgColor)
        ctx.setLineWidth(max(1.5, s * 0.04))
        ctx.setLineCap(.round)
        for dx in [-0.06, 0.0, 0.06] as [CGFloat] {
            ctx.move(to: CGPoint(x: c.x + dx * s, y: c.y + s * 0.3))
            ctx.addLine(to: CGPoint(x: c.x + dx * s * 2.2, y: c.y + s * 0.46))
        }
        ctx.strokePath()
    }

    /// 字牌 — winds & dragons. Draw the glyph, red for 中, green for 發, framed for 白.
    private func mshDrawHonor(_ honor: MSHHonor, in rect: CGRect) {
        let color: UIColor
        switch honor {
        case .red:   color = MSHTheme.vermilion
        case .green: color = MSHTheme.tableGreen
        case .white:
            // 白 draws an empty blue frame rather than a glyph.
            guard let ctx = UIGraphicsGetCurrentContext() else { return }
            let frame = rect.insetBy(dx: rect.width * 0.12, dy: rect.height * 0.08)
            ctx.setStrokeColor(UIColor(red: 0.16, green: 0.36, blue: 0.62, alpha: 1).cgColor)
            ctx.setLineWidth(max(2, rect.width * 0.06))
            let p = UIBezierPath(rect: frame)
            p.stroke()
            // Inner diagonal accents.
            ctx.move(to: CGPoint(x: frame.minX, y: frame.minY))
            ctx.addLine(to: CGPoint(x: frame.minX + frame.width * 0.28, y: frame.minY))
            ctx.strokePath()
            return
        default:
            color = MSHTheme.backgroundDark
        }
        mshDrawText(honor.glyph, in: rect,
                    font: mshCJKFont(rect.height * 0.72),
                    color: color)
    }

    // MARK: - Layout helpers

    /// Positions for 1...9 pips in a face rect, arranged like real tiles.
    private func mshLayoutPoints(for count: Int, in rect: CGRect) -> [CGPoint] {
        func grid(cols: Int, rows: Int) -> [CGPoint] {
            var pts: [CGPoint] = []
            for r in 0..<rows {
                for c in 0..<cols {
                    let x = rect.minX + rect.width * (CGFloat(c) + 0.5) / CGFloat(cols)
                    let y = rect.minY + rect.height * (CGFloat(r) + 0.5) / CGFloat(rows)
                    pts.append(CGPoint(x: x, y: y))
                }
            }
            return pts
        }
        switch count {
        case 1:
            return [CGPoint(x: rect.midX, y: rect.midY)]
        case 2:
            return [CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.28),
                    CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.72)]
        case 3:
            return [CGPoint(x: rect.minX + rect.width * 0.22, y: rect.minY + rect.height * 0.2),
                    CGPoint(x: rect.midX, y: rect.midY),
                    CGPoint(x: rect.maxX - rect.width * 0.22, y: rect.maxY - rect.height * 0.2)]
        case 4:
            return grid(cols: 2, rows: 2)
        case 5:
            return grid(cols: 2, rows: 2) + [CGPoint(x: rect.midX, y: rect.midY)]
        case 6:
            return grid(cols: 2, rows: 3)
        case 7:
            // Row of 3 on top, 2x2 below.
            var pts = [CGPoint]()
            for c in 0..<3 {
                pts.append(CGPoint(x: rect.minX + rect.width * (CGFloat(c) + 0.5) / 3,
                                   y: rect.minY + rect.height * 0.2))
            }
            for r in 0..<2 {
                for c in 0..<2 {
                    pts.append(CGPoint(x: rect.minX + rect.width * (CGFloat(c) + 0.5) / 2,
                                       y: rect.minY + rect.height * (CGFloat(r) + 0.5) / 2 * 0.9 + rect.height * 0.4))
                }
            }
            return pts
        case 8:
            return grid(cols: 2, rows: 4)
        case 9:
            return grid(cols: 3, rows: 3)
        default:
            return [CGPoint(x: rect.midX, y: rect.midY)]
        }
    }

    private func mshDotDiameter(for count: Int, in rect: CGRect) -> CGFloat {
        switch count {
        case 1: return min(rect.width, rect.height) * 0.5
        case 2, 3: return min(rect.width, rect.height) * 0.34
        case 4, 5, 6: return min(rect.width, rect.height) * 0.3
        default: return min(rect.width, rect.height) * 0.26
        }
    }

    private func mshCJKFont(_ size: CGFloat) -> UIFont {
        UIFont(name: "PingFangSC-Semibold", size: size)
            ?? UIFont.systemFont(ofSize: size, weight: .bold)
    }

    private func mshDrawText(_ string: String, in rect: CGRect, font: UIFont, color: UIColor) {
        let para = NSMutableParagraphStyle()
        para.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: para
        ]
        let size = (string as NSString).size(withAttributes: attrs)
        let drawRect = CGRect(x: rect.minX,
                              y: rect.midY - size.height / 2,
                              width: rect.width,
                              height: size.height)
        (string as NSString).draw(in: drawRect, withAttributes: attrs)
    }
}
