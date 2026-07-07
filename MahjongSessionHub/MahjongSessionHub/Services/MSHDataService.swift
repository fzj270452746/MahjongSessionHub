//
//  MSHDataService.swift
//  MahjongSessionHub
//
//  Service layer over Core Data. All controllers talk to this — never to Core Data directly.
//

import CoreData
import UIKit

final class MSHDataService {

    static let shared = MSHDataService()

    private var context: NSManagedObjectContext { MSHPersistence.shared.context }
    private init() {}

    // MARK: - Players

    func mshAllPlayers() -> [MSHPlayer] {
        let request = MSHPlayer.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "totalScore", ascending: false)]
        return (try? context.fetch(request)) ?? []
    }

    @discardableResult
    func mshCreatePlayer(name: String, colorKey: String? = nil) -> MSHPlayer {
        let player = MSHPlayer(context: context)
        player.id = UUID()
        player.name = name
        player.avatarColor = colorKey ?? name
        player.totalScore = 0
        player.winCount = 0
        MSHPersistence.shared.save()
        return player
    }

    func mshDeletePlayer(_ player: MSHPlayer) {
        context.delete(player)
        MSHPersistence.shared.save()
    }

    func mshRenamePlayer(_ player: MSHPlayer, to name: String) {
        player.name = name
        MSHPersistence.shared.save()
    }

    // MARK: - Sessions

    func mshAllSessions() -> [MSHSession] {
        let request = MSHSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        return (try? context.fetch(request)) ?? []
    }

    /// The most recent session is treated as the "current" one on the Home dashboard.
    func mshCurrentSession() -> MSHSession? {
        mshAllSessions().first
    }

    @discardableResult
    func mshCreateSession(title: String,
                          location: String,
                          date: Date,
                          notes: String,
                          players: [MSHPlayer]) -> MSHSession {
        let session = MSHSession(context: context)
        session.id = UUID()
        session.title = title
        session.location = location
        session.date = date
        session.notes = notes
        session.players = NSSet(array: players)
        MSHPersistence.shared.save()
        return session
    }

    func mshDeleteSession(_ session: MSHSession) {
        context.delete(session)
        MSHPersistence.shared.save()
    }

    func mshRounds(for session: MSHSession) -> [MSHRound] {
        let set = session.rounds as? Set<MSHRound> ?? []
        return set.sorted { ($0.timestamp ?? .distantPast) > ($1.timestamp ?? .distantPast) }
    }

    // MARK: - Rounds

    @discardableResult
    func mshRecordRound(in session: MSHSession,
                        winner: MSHPlayer,
                        score: Int,
                        tiles: [MSHTile]) -> MSHRound {
        let round = MSHRound(context: context)
        round.id = UUID()
        round.winner = winner.name
        round.score = Int64(score)
        round.timestamp = Date()
        round.winningTiles = MSHTile.encode(tiles)
        round.session = session

        // Update the winner's aggregate stats.
        winner.winCount += 1
        winner.totalScore += Int64(score)

        MSHPersistence.shared.save()
        return round
    }

    func mshDeleteRound(_ round: MSHRound) {
        // Roll back the winner's aggregates if we can match by name.
        if let name = round.winner,
           let player = mshAllPlayers().first(where: { $0.name == name }) {
            player.winCount = max(0, player.winCount - 1)
            player.totalScore -= round.score
        }
        context.delete(round)
        MSHPersistence.shared.save()
    }

    func mshAllRounds() -> [MSHRound] {
        let request = MSHRound.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        return (try? context.fetch(request)) ?? []
    }

    // MARK: - Statistics

    struct MSHStats {
        var totalSessions: Int
        var totalRounds: Int
        var bestPlayer: String
        var highestScore: Int
        var averageScore: Int
    }

    func mshComputeStats() -> MSHStats {
        let sessions = mshAllSessions()
        let rounds = mshAllRounds()
        let scores = rounds.map { Int($0.score) }
        let highest = scores.max() ?? 0
        let average = scores.isEmpty ? 0 : scores.reduce(0, +) / scores.count
        let best = mshAllPlayers().first
        return MSHStats(totalSessions: sessions.count,
                        totalRounds: rounds.count,
                        bestPlayer: best?.name ?? "—",
                        highestScore: highest,
                        averageScore: average)
    }

    func mshPlayerRanking() -> [MSHPlayer] {
        mshAllPlayers().sorted {
            if $0.totalScore != $1.totalScore { return $0.totalScore > $1.totalScore }
            return $0.winCount > $1.winCount
        }
    }

    // MARK: - Demo seeding

    /// Ensures the app never shows an empty state on first launch.
    func mshSeedDemoDataIfNeeded() {
        guard mshAllSessions().isEmpty && mshAllPlayers().isEmpty else { return }

        let names = ["Jade", "Amber", "River", "Sky"]
        let players = names.map { mshCreatePlayer(name: $0, colorKey: $0) }

        let calendar = Calendar.current
        let demoSessions: [(String, String, Int)] = [
            ("Friday Night Table", "Downtown Loft", 0),
            ("Weekend Marathon", "Lakeside House", 2),
            ("Autumn Classic", "Tea Garden", 6)
        ]

        for (title, location, daysAgo) in demoSessions {
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
            let session = mshCreateSession(title: title,
                                           location: location,
                                           date: date,
                                           notes: "Seeded demo session.",
                                           players: players)
            // Seed a few rounds each.
            for _ in 0..<Int.random(in: 3...6) {
                let winner = players.randomElement()!
                mshRecordRound(in: session,
                               winner: winner,
                               score: [8, 12, 16, 24, 32, 48].randomElement()!,
                               tiles: MSHTile.randomWinningCombo())
            }
        }
        MSHPersistence.shared.save()
    }
}
