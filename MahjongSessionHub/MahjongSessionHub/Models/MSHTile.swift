//
//  MSHTile.swift
//  MahjongSessionHub
//
//  Value model describing a single mahjong tile. Drawn by MSHTileView.
//

import UIKit

/// The four tile families supported by the app.
enum MSHTileSuit: String, Codable, CaseIterable {
    case wan    // 萬 characters
    case tong   // 筒 dots / circles
    case suo    // 索 bamboo
    case honor  // 字牌 winds & dragons
}

/// Concrete honor tiles.
enum MSHHonor: String, Codable, CaseIterable {
    case east, south, west, north      // winds
    case red, green, white             // dragons

    var glyph: String {
        switch self {
        case .east: return "東"
        case .south: return "南"
        case .west: return "西"
        case .north: return "北"
        case .red: return "中"
        case .green: return "發"
        case .white: return "白"
        }
    }
}

/// A single tile. `value` is 1...9 for the numbered suits and ignored for honors.
struct MSHTile: Codable, Equatable {
    var suit: MSHTileSuit
    var value: Int
    var honor: MSHHonor?

    init(suit: MSHTileSuit, value: Int) {
        self.suit = suit
        self.value = value
        self.honor = nil
    }

    init(honor: MSHHonor) {
        self.suit = .honor
        self.value = 0
        self.honor = honor
    }

    // MARK: - Serialization (compact token stored on MSHRound.winningTiles)

    /// Encodes to a short token like "w5", "t9", "s1", "he".
    var token: String {
        switch suit {
        case .wan: return "w\(value)"
        case .tong: return "t\(value)"
        case .suo: return "s\(value)"
        case .honor: return "h\(honorCode)"
        }
    }

    private var honorCode: String {
        switch honor ?? .east {
        case .east: return "e"
        case .south: return "s"
        case .west: return "w"
        case .north: return "n"
        case .red: return "r"
        case .green: return "g"
        case .white: return "b"
        }
    }

    init?(token: String) {
        guard let first = token.first else { return nil }
        let rest = String(token.dropFirst())
        switch first {
        case "w": self.init(suit: .wan, value: Int(rest) ?? 1)
        case "t": self.init(suit: .tong, value: Int(rest) ?? 1)
        case "s": self.init(suit: .suo, value: Int(rest) ?? 1)
        case "h":
            let honor: MSHHonor
            switch rest {
            case "e": honor = .east
            case "s": honor = .south
            case "w": honor = .west
            case "n": honor = .north
            case "r": honor = .red
            case "g": honor = .green
            case "b": honor = .white
            default: honor = .east
            }
            self.init(honor: honor)
        default:
            return nil
        }
    }

    // MARK: - Convenience collections

    static func encode(_ tiles: [MSHTile]) -> String {
        tiles.map { $0.token }.joined(separator: ",")
    }

    static func decode(_ string: String?) -> [MSHTile] {
        guard let string = string, !string.isEmpty else { return [] }
        return string.split(separator: ",").compactMap { MSHTile(token: String($0)) }
    }

    /// A full ready-hand example used on the Home hero banner.
    static var sampleHand: [MSHTile] {
        [
            MSHTile(suit: .wan, value: 1), MSHTile(suit: .wan, value: 1),
            MSHTile(suit: .tong, value: 2), MSHTile(suit: .tong, value: 3), MSHTile(suit: .tong, value: 4),
            MSHTile(suit: .suo, value: 6), MSHTile(suit: .suo, value: 7), MSHTile(suit: .suo, value: 8),
            MSHTile(honor: .red), MSHTile(honor: .red), MSHTile(honor: .red),
            MSHTile(suit: .wan, value: 9), MSHTile(suit: .wan, value: 9)
        ]
    }

    /// A short winning combo for round/history thumbnails.
    static func randomWinningCombo() -> [MSHTile] {
        let combos: [[MSHTile]] = [
            [MSHTile(suit: .tong, value: 2), MSHTile(suit: .tong, value: 3), MSHTile(suit: .tong, value: 4)],
            [MSHTile(suit: .suo, value: 7), MSHTile(suit: .suo, value: 8), MSHTile(suit: .suo, value: 9)],
            [MSHTile(suit: .wan, value: 1), MSHTile(suit: .wan, value: 1), MSHTile(suit: .wan, value: 1)],
            [MSHTile(honor: .green), MSHTile(honor: .green), MSHTile(honor: .green)],
            [MSHTile(suit: .wan, value: 5), MSHTile(suit: .wan, value: 6), MSHTile(suit: .wan, value: 7)],
            [MSHTile(honor: .east), MSHTile(honor: .east), MSHTile(suit: .tong, value: 8)]
        ]
        return combos.randomElement() ?? combos[0]
    }
}
