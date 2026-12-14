//
//  MostPopularMovies.swift
//  MovieQuiz
//
//  Created by Yana Vitoshkina on 01.12.2026.
//
import Foundation

struct MostPopularMovies: Codable {
    let errorMessage: String?
    let items: [MostPopularMovie]
    
}

struct MostPopularMovie: Codable {
    let title: String
    let rating: String
    let imageURL: URL

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        title = try container.decode(String.self, forKey: .title)
        
        if let ratingString = try? container.decode(String.self, forKey: .rating) {
            rating = ratingString                       // формат заглушки: "7.2"
        } else {
            let ratingNumber = try container.decode(Double.self, forKey: .rating)
            rating = String(ratingNumber)               // формат API: 8 → "8.0"
        }
        
        imageURL = try container.decode(URL.self, forKey: .imageURL)
    }
    
    var resizedImageURL: URL {
        // создаем строку из адреса
        let urlString = imageURL.absoluteString
        //  обрезаем лишнюю часть и добавляем модификатор желаемого качества
        let imageUrlString = urlString.components(separatedBy: "._")[0] + "._V0_UX600_.jpg"
        
        // пытаемся создать новый адрес, если не получается возвращаем старый
        guard let newURL = URL(string: imageUrlString) else {
            return imageURL
        }
        
        return newURL
    }
    
    private enum CodingKeys : String, CodingKey {
        case title = "fullTitle"
        case rating = "imDbRating"
        case imageURL = "image"
    }
}
