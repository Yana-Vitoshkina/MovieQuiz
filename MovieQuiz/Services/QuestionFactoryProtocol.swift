//
//  Untitled.swift
//  MovieQuiz
//
//  Created by Yana Vitoshkina on 16.11.2026.
//
import Foundation

protocol QuestionFactoryProtocol: AnyObject {
    func loadData()
    func requestNextQuestion()
}
