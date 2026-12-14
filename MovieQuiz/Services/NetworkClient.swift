//
//  NetworkClient.swift
//  MovieQuiz
//
//  Created by Yana Vitoshkina on 01.12.2026.
//
import Foundation

protocol NetworkRouting {
    func fetch(url: URL, handler: @escaping (Result<Data, Error>) -> Void)
}

enum NetworkError: Error {
    case codeError
    case serverError
}

/// Отвечает за загрузку данных по URL
struct NetworkClient: NetworkRouting {
    
    func fetch(url: URL, handler: @escaping (Result<Data, Error>) -> Void) {
        let request = URLRequest(url: url)
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                // Проверяем, пришла ли ошибка
                if let error = error {
                    handler(.failure(error))
                    return
                }
                
                // Проверяем, что нам пришёл успешный код ответа
                if let response = response as? HTTPURLResponse,
                   response.statusCode < 200 || response.statusCode >= 300 {
                    handler(.failure(NetworkError.codeError))
                    return
                }
                
                // Возвращаем данные
                guard let data = data else {
                    handler(.failure(NetworkError.codeError))
                    return
                }
                
                handler(.success(data))
            }
        }
        
        task.resume()
    }
}
