//
//  Untitled.swift
//  MovieQuiz
//
//  Created by Yana Vitoshkina on 16.11.2026.
//
import Foundation

protocol QuestionFactoryDelegate: AnyObject {
    func didReceiveNextQuestion(question: QuizQuestion?)
    func didLoadDataFromServer() // сообщение об успешной загрузке
    func didFailToLoadData(with error: Error) // сообщение об ошибке загрузки
    func didFailToLoadImage(with error: Error) // сообщение об ошибке загрузки изображения
}
