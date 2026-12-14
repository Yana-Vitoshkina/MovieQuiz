//
//  MovieQuizPresenter.swift
//  MovieQuiz
//
//  Created by Yana Vitoshkina on 14.12.2026.
//
import UIKit
final class MovieQuizPresenter: QuestionFactoryDelegate {
    
    func loadData() {
        questionFactory = QuestionFactory(moviesLoader: MoviesLoader(), delegate: self)
        questionFactory?.loadData()
    }
    
    weak var viewController: MovieQuizViewControllerProtocol?
    let statisticService: StatisticServiceProtocol = StatisticService()
    private var questionFactory: QuestionFactoryProtocol?
    var currentQuestion: QuizQuestion?
    let questionsAmount: Int = 10
    private var currentQuestionIndex: Int = 0
    var correctAnswers: Int = 0
    
    init(viewController: MovieQuizViewControllerProtocol) {
            self.viewController = viewController
    }
    
    func isLastQuestion() -> Bool {
            currentQuestionIndex == questionsAmount - 1
    }
        
    func resetQuestionIndex() {
            currentQuestionIndex = 0
    }
        
    func switchToNextQuestion() {
            currentQuestionIndex += 1
    }
    
    func convert(model: QuizQuestion) -> QuizStepViewModel {
            QuizStepViewModel(
                image: UIImage(data: model.image) ?? UIImage(),
                question: model.text,
                questionNumber: "\(currentQuestionIndex + 1)/\(questionsAmount)"
            )
    }
        
    func yesButtonClicked() {
        guard let currentQuestion else { return }
        proceedWithAnswer(isCorrect: currentQuestion.correctAnswer)
    }

    func noButtonClicked() {
        guard let currentQuestion else { return }
        proceedWithAnswer(isCorrect: !currentQuestion.correctAnswer)
    }

    // подсчитывает правильные ответы
    private func didAnswer(isCorrectAnswer: Bool) {
        if isCorrectAnswer {
            correctAnswers += 1
        }
    }
    
    // MARK: - QuestionFactoryDelegate
    
    func didLoadDataFromServer() {
            viewController?.hideLoadingIndicator()
            questionFactory?.requestNextQuestion()
    }
        
    func didFailToLoadData(with error: Error) {
        let message = error.localizedDescription
        viewController?.showNetworkError(message: message)
    }
    
    func didReceiveNextQuestion(question: QuizQuestion?) {
        guard let question = question else {
            return
        }
        currentQuestion = question
        let viewModel = convert(model: question)
        DispatchQueue.main.async { [weak self] in
            self?.viewController?.show(quiz: viewModel)
        }
    }
        
    func didFailToLoadImage(with error: Error) {
        print("Не удалось загрузить изображение: \(error.localizedDescription)")
    }
       
    
    // собирает текст сообщения для алерта из статистики сервиса
    func makeResultsMessage() -> String {
        
        let bestGame = statisticService.bestGame
        let gamesCount = statisticService.gamesCount
        let totalAccuracy = statisticService.totalAccuracy

        let dateText = bestGame.date.dateTimeString
        let correct = bestGame.correct
        let total = bestGame.total
        
        let accuracy = String(format: "%.2f", totalAccuracy)
        
        let message = "\(AppStrings.yourResult) \(correctAnswers)/\(questionsAmount)\n\(AppStrings.gamesCount) \(gamesCount)\n\(AppStrings.bestRecord) \(correct)/\(total) (\(dateText))\n\(AppStrings.averageAccuracy) \(accuracy)%"
        
        return message
    }
    
    func restartGame() {
        currentQuestionIndex = 0
        correctAnswers = 0
        questionFactory?.requestNextQuestion()
        viewController?.showLoadingIndicator()
    }
    
    // меняет цвет рамки и через секунду переходит к следующему вопросу
    func proceedWithAnswer(isCorrect: Bool) {
        didAnswer(isCorrectAnswer: isCorrect)

        viewController?.highlightImageBorder(isCorrectAnswer: isCorrect)

        // запускаем задачу через 1 секунду с помощью диспетчера задач
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self else { return }
            self.proceedToNextQuestionOrResults()
        }
    }
    
    // приватный метод, который содержит логику перехода в один из сценариев
    func proceedToNextQuestionOrResults() {
        if self.isLastQuestion() {
            // сохраняем текущий результат
            statisticService.store(correct: correctAnswers, total: questionsAmount)
            
            // идём в состояние "Результат квиза"
            let viewModel = QuizResultsViewModel(
                title: AppStrings.roundOver,
                text: makeResultsMessage(),
                buttonText: AppStrings.playAgain)
                viewController?.show(quiz: viewModel)
        } else {
            self.switchToNextQuestion()
            viewController?.showLoadingIndicator()
            questionFactory?.requestNextQuestion()
        }
    }
}
