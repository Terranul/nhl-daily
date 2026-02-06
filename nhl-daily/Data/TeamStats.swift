//
//  TeamStats.swift
//  nhl-daily
//
//  Created by Ben Faraone on 2025-11-22.
//

import Foundation

// the total stats for a given team for the entire season
struct TeamSeasonStats: Decodable {
    let season: String // format "20252026"
    let skaters: [SkaterStats]
    let goalies: [GoaltenderStats]
}

struct SkaterStats: Decodable {
    let playerId: Int
    let firstName: [String : String] // use key "default"
    let lastName: [String : String] // use key "default"
    let positionCode: String
    let goals: Int
    let assists: Int
    let points: Int
    let plusMinus: Int
    let shots: Int
    let penaltyMinutes: Int
}

struct GoaltenderStats: Decodable {
    let playerId: Int
    let firstName: [String : String] // use key "default"
    let lastName: [String : String] // use key "default"
    let gamesPlayed: Int
    let wins: Int
    let shutouts: Int
    let goalsAgainstAverage: Double
    let savePercentage: Double
}

