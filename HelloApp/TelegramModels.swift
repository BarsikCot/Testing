import Foundation

struct TelegramChat: Equatable {
    let id: Int64
    let title: String
    let lastMessage: TelegramMessage?
    let unreadCount: Int
}

struct TelegramMessage: Equatable {
    let id: Int64
    let chatId: Int64
    let text: String
    let date: Date
    let isOutgoing: Bool
    let sendingState: String?
}

enum TelegramAuthorizationState: Equatable {
    case loading
    case waitingForPhoneNumber
    case waitingForCode(phoneNumber: String?)
    case waitingForPassword
    case waitingForRegistration
    case ready
    case unsupported(String)
    case failed(String)
}

struct TelegramServiceError: LocalizedError {
    let message: String
    let code: Int?

    init(message: String, code: Int? = nil) {
        self.message = message
        self.code = code
    }

    var errorDescription: String? {
        if let code = code {
            return "\(message) (code \(code))"
        }
        return message
    }
}

extension Notification.Name {
    static let telegramAuthorizationDidChange = Notification.Name("KissClientTelegramAuthorizationDidChange")
    static let telegramChatsDidChange = Notification.Name("KissClientTelegramChatsDidChange")
    static let telegramMessagesDidChange = Notification.Name("KissClientTelegramMessagesDidChange")
}
