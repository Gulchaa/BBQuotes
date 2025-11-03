//
//  FetchService.swift
//  BBQuotes
//
//  Created by Gulchin Ibragimli on 05.03.25.
//

import Foundation

struct FetchService {
    private enum FetchError: Error {
        case badResponse
    }
    
    private let baseURL = URL(string: "https://breaking-bad-api-six.vercel.app/api")!
    
    //https://breaking-bad-api-six.vercel.app/api/quotes/random?production=Breaking+Bad
    func fetchQuote(from show: String) async throws -> Quote {
        //Build fetch URL
        let quoteURL = baseURL.appending(path: "quotes/random")
        let fetchURL = quoteURL
            .appending(queryItems: [URLQueryItem(name: "production", value: show)])
        
        //Fetch data
        let (data, response) = try await URLSession.shared.data(from: fetchURL)
        
        //Handle response
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw FetchError.badResponse
        }
        
        //Decode data
        let quote = try JSONDecoder().decode(Quote.self, from: data)
        
        //Return quote
        return quote
    }
    
    func fetchCharacter(_ name: String) async throws -> Char{
        let characterURL = baseURL.appending(path: "characters")
        let fetchURL = characterURL
            .appending(queryItems: [URLQueryItem(name: "name", value: name)])
        
        let (data, response) = try await URLSession.shared.data(from: fetchURL)
        
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw FetchError.badResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        let characters = try decoder.decode([Char].self, from: data)
        
        return characters[0]
    }
//    func fetchRandomCharacter(showName name: String) async throws -> Char{
//        let characterURL = baseURL.appending(path: "characters")
//        let fetchURL = characterURL
//            .appending(queryItems: [URLQueryItem(name: "random", value: name)])
//        
//        let (data, response) = try await URLSession.shared.data(from: fetchURL)
//        
//        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
//            throw FetchError.badResponse
//        }
//        
//        let decoder = JSONDecoder()
//        decoder.keyDecodingStrategy = .convertFromSnakeCase
//        
//        let characters = try decoder.decode([Char].self, from: data)
//        
//        return characters[0]
//    }
    
    func fetchDeath(for characterr: String) async throws -> Death?{
        let fetchURL = baseURL.appending(path: "deaths")
        
        let (data, response) = try await URLSession.shared.data(from: fetchURL)
        
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw FetchError.badResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        let deaths = try decoder.decode([Death].self, from: data)
        
        for death in deaths {
            if death.character == characterr {
                return death
            }
        }
        return nil
    }
    
    func fetchEpisode(from show: String) async throws -> Episode?{
        let episodeURL = baseURL.appending(path: "episodes")
        let fetchURL = episodeURL
            .appending(queryItems: [URLQueryItem(name: "production", value: show)])
        
        let (data, response) = try await URLSession.shared.data(from: fetchURL)
        
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw FetchError.badResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        let episodes = try decoder.decode([Episode].self, from: data)
        
        return episodes.randomElement()
    }
}
