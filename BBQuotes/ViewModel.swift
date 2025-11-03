//
//  ViewModel.swift
//  BBQuotes
//
//  Created by Gulchin Ibragimli on 05.03.25.
//

import Foundation

@Observable
@MainActor
class ViewModel: ObservableObject{
    
    enum FetchStatus{
        case notStarted
        case fetching
        case successQuote
        case successEpisode
        case failed(error: Error)
        
        static func == (lhs: FetchStatus, rhs: FetchStatus) -> Bool {
                switch (lhs, rhs) {
                case (.notStarted, .notStarted), (.fetching, .fetching), (.successQuote, .successQuote), (.successEpisode, .successEpisode):
                    return true
                case (.failed, .failed): // ❌ Cannot compare errors directly
                    return false
                default:
                    return false
                }
            }
    }
    
    private(set) var status: FetchStatus = .notStarted
    
    private let fetcher = FetchService()
    
    var quote: Quote
    var character: Char
    var episode: Episode
    
    init(){
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        let quoteData = try! Data(contentsOf: Bundle.main.url(forResource: "samplequote", withExtension: "json")!)
        quote = try! decoder.decode(Quote.self, from: quoteData)
        
        let characterData = try! Data(contentsOf: Bundle.main.url(forResource: "samplecharacter", withExtension: "json")!)
        character = try! decoder.decode(Char.self, from: characterData)
        
        let episodeData = try! Data(contentsOf: Bundle.main.url(forResource: "sampleepisode", withExtension: "json")!)
        episode = try! decoder.decode(Episode.self, from: episodeData)
    }
    
    func getQuoteData(for show: String) async {
        status = .fetching
        do{
            quote = try await fetcher.fetchQuote(from: show)
            
            character = try await fetcher.fetchCharacter(quote.character)
            
            character.death = try await fetcher.fetchDeath(for: character.name)
            
            status = .successQuote
            
        }catch{
            status = .failed(error: error)
        }
    }
    
    func getEpisode(for show: String) async {
        status = .fetching
        do{
            if let unwrappedEpisode = try await fetcher.fetchEpisode(from: show){
                episode = unwrappedEpisode
            }
            status = .successEpisode
        }catch{
            status = .failed(error: error)
        }
    }
    
}
