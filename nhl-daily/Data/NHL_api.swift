//
//  NHL_api.swift
//  nhl-daily
//
//  Created by Ben Faraone on 2025-11-15.
//

import Foundation
import SwiftUI
import Combine

class NHL_api: ObservableObject{
    
    @Published var boxScore : [BoxScore] = []
    @Published var schedule: Schedule? = nil
    @Published var prevStandings: Standing? = nil
    @Published var curStandings: Standing? = nil
    @Published var teamStats: [TeamSeasonStats] = []
    
    // handle all calls to the api, returning only json values
    // populateStats details whether you want to call the api to get the stats of a game or the stats for team
    //  -> only applicable to differentiate results for a game in the future vs ongoing or completed
    func populateSchedule(url: String, populateStats: Bool) throws {
        // reset box score becuase we are on a new day
        // othewise this ends up appending onto the previous or next day
        boxScore = []
        
        // turn the string into a valid url to give to URL session]
        guard let url = URL(string: url) else {
            throw NSError()
        }
        URLSession.shared.dataTask(with: url) {data ,_,_ in
            guard let data = data else {
                return
            }
            // continue if no issues
            DispatchQueue.main.async {
                do {
                    self.schedule = try JSONDecoder().decode(Schedule.self, from: data)
                    //print(self.schedule!.games.first!.awayTeam.abbrev)
                    // with the game data, now we can populate the stats
                    if (populateStats) {
                        try self.populateArrayOfGames()
                    } else {
                        try self.populateArrayOfTeamStats()
                    }
                } catch {
                    print("Decoding error:", error)
                }
            }
        }.resume()
    }
    
    // populates the box score by calling the nhl api with a given game
    func populateGameStats(url: String, completion: @escaping (BoxScore) -> Void) throws {
        
        guard let url = URL(string: url) else {
            throw NSError()
        }
        URLSession.shared.dataTask(with: url) {data ,_,_ in
            guard let data = data else {
                return
            }
            // continue if no issues
            DispatchQueue.main.async {
                do {
                    // here we give the data back to the iterator
                    completion(try JSONDecoder().decode(BoxScore.self, from: data))
                } catch {
                     print("issue creating schedule: gameStats")
                }
            }
        }.resume()
    }
    
    func populateStandings(url: String, prev: Bool) throws{
        
        guard let url = URL(string: url) else {
            throw NSError()
        }
        URLSession.shared.dataTask(with: url) {data ,_,_ in
            guard let data = data else {
                return
            }
            // continue if no issues
            DispatchQueue.main.async {
                do {
                    // here we give the data back to the iterator
                    if (prev) {
                        self.prevStandings = try JSONDecoder().decode(Standing.self, from: data)
                    } else {
                        self.curStandings = try JSONDecoder().decode(Standing.self, from: data)
                    }
                } catch {
                     print("issue creating schedule: standings")
                }
            }
        }.resume()
    }
    
    func populateSeasonStats(url: String, completion: @escaping (TeamSeasonStats) -> Void) throws {
        
        guard let url = URL(string: url) else {
            throw NSError()
        }
        
        URLSession.shared.dataTask(with: url) {data, _,_ in
            guard let data = data else {
                return
            }
            DispatchQueue.main.async {
                do {
                    let result = try JSONDecoder().decode(TeamSeasonStats.self, from: data)
                    completion(result)
                } catch {
                    print("Issue creating season stats")
                }
            }
            
        }
    }
    
    // must be called when schedule is non-nil!!
    func populateArrayOfGames() throws{
        for game in schedule!.games {
            try populateGameStats(url: "https://api-web.nhle.com/v1/gamecenter/\(game.id)/boxscore") {score in
                self.boxScore.append(score)
            }
        }
    }
    
    // must be called when schedule is non-nil!!
    func populateArrayOfTeamStats() throws {
        for game in schedule!.games {
            // the team is referenced using the team code (which luckily is the same as the team abbreviation)
            try populateSeasonStats(url: "https://api-web.nhle.com/v1/club-stats/\(game.awayTeam.abbrev)/now") { result in
                self.teamStats.append(result)
            }
            try populateSeasonStats(url: "https://api-web.nhle.com/v1/club-stats/\(game.homeTeam.abbrev)/now") { result in
                self.teamStats.append(result)
            }
        }
    }
    

}
