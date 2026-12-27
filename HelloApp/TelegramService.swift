import Foundation
import UIKit
import TDLibKit

private struct TelegramCredentials {
    let apiId: Int
    let apiHash: String
}

final class TelegramService {
    static let shared = TelegramService()

    private var manager: TDLibClientManager?
    private var client: TDLibClient?
    private var parametersRequested = false
    private var credentials: TelegramCredentials?
    private var isLoadingChats = false
    private var chatLoadCallbacks: [(Swift.Error?) -> Void] = []
    private var messagesByChat: [Int64: [TelegramMessage]] = [:]

    private(set) var authorizationState: TelegramAuthorizationState = .loading
    private(set) var chats: [TelegramChat] = []

    private init() {}

    func start() {
        guard client == nil else {
            requestAuthorizationState()
            return
        }

        // TDLibKit permits only one manager because td_receive has a single
        // receiver. The manager and client live for the lifetime of the app.
        let manager = TDLibClientManager()
        self.manager = manager
        client = manager.createClient { [weak self] data, _ in
            self?.handleUpdate(data)
        }
        requestAuthorizationState()
    }

    func retry() {
        parametersRequested = false
        setAuthorizationState(.loading)
        start()
    }

    func submitPhoneNumber(_ phoneNumber: String, completion: @escaping (Result<Void, Swift.Error>) -> Void) {
        let phoneNumber = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !phoneNumber.isEmpty else {
            completion(.failure(TelegramServiceError(message: "Enter your phone number.")))
            return
        }
        request([
            "@type": "setAuthenticationPhoneNumber",
            "phone_number": phoneNumber
        ]) { [weak self] result in
            switch result {
            case .success:
                self?.setAuthorizationState(.waitingForCode(phoneNumber: phoneNumber))
                completion(.success(()))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func submitCode(_ code: String, completion: @escaping (Result<Void, Swift.Error>) -> Void) {
        let code = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty else {
            completion(.failure(TelegramServiceError(message: "Enter the authentication code.")))
            return
        }
        request([
            "@type": "checkAuthenticationCode",
            "code": code
        ]) { [weak self] result in
            switch result {
            case .success:
                self?.setAuthorizationState(.loading)
                completion(.success(()))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func submitPassword(_ password: String, completion: @escaping (Result<Void, Swift.Error>) -> Void) {
        request([
            "@type": "checkAuthenticationPassword",
            "password": password
        ]) { [weak self] result in
            switch result {
            case .success:
                self?.setAuthorizationState(.loading)
                completion(.success(()))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func register(firstName: String, lastName: String, completion: @escaping (Result<Void, Swift.Error>) -> Void) {
        let firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !firstName.isEmpty else {
            completion(.failure(TelegramServiceError(message: "Enter your first name.")))
            return
        }
        request([
            "@type": "registerUser",
            "first_name": firstName,
            "last_name": lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            "disable_notification": false
        ]) { [weak self] result in
            switch result {
            case .success:
                self?.setAuthorizationState(.loading)
                completion(.success(()))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func loadChats(completion: ((Swift.Error?) -> Void)? = nil) {
        if let completion = completion {
            chatLoadCallbacks.append(completion)
        }
        guard authorizationState == .ready else {
            finishChatLoad(TelegramServiceError(message: "Sign in to Telegram first."))
            return
        }
        guard !isLoadingChats else {
            return
        }
        isLoadingChats = true
        request([
            "@type": "getChats",
            "chat_list": ["@type": "chatListMain"],
            "limit": 100
        ]) { [weak self] result in
            guard let self = self else {
                return
            }
            switch result {
            case .failure(let error):
                self.finishChatLoad(self.sanitized(error))
            case .success(let dictionary):
                let ids = (TelegramJSON.array(dictionary, "chat_ids") ?? []).compactMap {
                    TelegramJSON.int64Value($0)
                }
                if ids.isEmpty {
                    self.chats = []
                    self.postChatsChanged()
                    self.finishChatLoad(nil)
                } else {
                    self.fetchChats(ids)
                }
            }
        }
    }

    func messages(forChatId chatId: Int64) -> [TelegramMessage] {
        messagesByChat[chatId] ?? []
    }

    func loadHistory(chatId: Int64, completion: ((Swift.Error?) -> Void)? = nil) {
        request([
            "@type": "getChatHistory",
            "chat_id": NSNumber(value: chatId),
            "from_message_id": 0,
            "limit": 100,
            "offset": 0,
            "only_local": false
        ]) { [weak self] result in
            switch result {
            case .failure(let error):
                completion?(self?.sanitized(error) ?? error)
            case .success(let dictionary):
                let messages = (TelegramJSON.array(dictionary, "messages") ?? [])
                    .compactMap { $0 as? [String: Any] }
                    .compactMap { TelegramParser.message(from: $0) }
                    .sorted { lhs, rhs in
                        if lhs.date == rhs.date {
                            return lhs.id < rhs.id
                        }
                        return lhs.date < rhs.date
                    }
                self?.messagesByChat[chatId] = messages
                self?.postMessagesChanged(chatId)
                completion?(nil)
            }
        }
    }

    func sendMessage(chatId: Int64, text: String, completion: @escaping (Result<TelegramMessage, Swift.Error>) -> Void) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            completion(.failure(TelegramServiceError(message: "Enter a message.")))
            return
        }
        let content: [String: Any] = [
            "@type": "inputMessageText",
            "text": [
                "@type": "formattedText",
                "text": text,
                "entities": [[String: Any]]()
            ],
            "clear_draft": true
        ]
        request([
            "@type": "sendMessage",
            "chat_id": NSNumber(value: chatId),
            "input_message_content": content
        ]) { [weak self] result in
            switch result {
            case .success(let dictionary):
                guard let message = TelegramParser.message(from: dictionary) else {
                    completion(.failure(TelegramServiceError(message: "Telegram returned an invalid message.")))
                    return
                }
                self?.upsertMessage(message)
                completion(.success(message))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func searchPublicChat(username: String, completion: @escaping (Result<TelegramChat, Swift.Error>) -> Void) {
        var username = username.trimmingCharacters(in: .whitespacesAndNewlines)
        if username.first == "@" {
            username.removeFirst()
        }
        guard !username.isEmpty else {
            completion(.failure(TelegramServiceError(message: "Enter a public username.")))
            return
        }
        request([
            "@type": "searchPublicChat",
            "username": username
        ]) { [weak self] result in
            switch result {
            case .success(let dictionary):
                guard let chat = TelegramParser.chat(from: dictionary) else {
                    completion(.failure(TelegramServiceError(message: "Telegram returned an invalid chat.")))
                    return
                }
                self?.upsertChat(chat)
                completion(.success(chat))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func markChatAsRead(_ chat: TelegramChat) {
        request([
            "@type": "viewChat",
            "chat_id": NSNumber(value: chat.id),
            "force_read": true
        ]) { _ in }
        if let index = chats.firstIndex(where: { $0.id == chat.id }) {
            let current = chats[index]
            chats[index] = TelegramChat(
                id: current.id,
                title: current.title,
                lastMessage: current.lastMessage,
                unreadCount: 0
            )
            postChatsChanged()
        }
    }

    func logout(completion: @escaping (Result<Void, Swift.Error>) -> Void) {
        request(["@type": "logOut"]) { [weak self] result in
            switch result {
            case .success:
                self?.messagesByChat.removeAll()
                self?.chats = []
                self?.postChatsChanged()
                self?.setAuthorizationState(.loading)
                completion(.success(()))
            case .failure(let error):
                completion(.failure(self?.sanitized(error) ?? error))
            }
        }
    }

    func shutdown() {
        guard let client = client else {
            return
        }
        try? client.send(
            query: TelegramJSONQuery(object: ["@type": "close"]),
            completion: nil
        )
    }

    private func requestAuthorizationState() {
        request(["@type": "getAuthorizationState"]) { [weak self] result in
            switch result {
            case .success(let dictionary):
                self?.handleAuthorizationState(dictionary)
            case .failure(let error):
                self?.setAuthorizationState(.failed(self?.friendlyError(error) ?? error.localizedDescription))
            }
        }
    }

    private func configureIfNeeded() {
        guard !parametersRequested else {
            return
        }
        parametersRequested = true
        guard let credentials = loadCredentials() else {
            setAuthorizationState(.failed(
                "Telegram API credentials are missing. Add the repository Actions secret and rebuild the IPA."
            ))
            return
        }
        self.credentials = credentials

        let paths: (database: String, files: String)
        do {
            paths = try Self.tdlibDirectories()
        } catch {
            setAuthorizationState(.failed(self.friendlyError(error)))
            return
        }
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        request([
            "@type": "setTdlibParameters",
            "api_id": credentials.apiId,
            "api_hash": credentials.apiHash,
            "application_version": version,
            "database_directory": paths.database,
            "files_directory": paths.files,
            "device_model": UIDevice.current.model,
            "system_language_code": Locale.current.identifier,
            "system_version": UIDevice.current.systemVersion,
            "use_chat_info_database": true,
            "use_file_database": true,
            "use_message_database": true,
            "use_secret_chats": true,
            "use_test_dc": false
        ]) { [weak self] result in
            switch result {
            case .success:
                self?.requestAuthorizationState()
            case .failure(let error):
                self?.parametersRequested = false
                self?.setAuthorizationState(.failed(self?.friendlyError(error) ?? error.localizedDescription))
            }
        }
    }

    private static func tdlibDirectories() throws -> (database: String, files: String) {
        guard let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw TelegramServiceError(message: "Application Support is unavailable.")
        }
        let root = appSupport.appendingPathComponent("KissClientTelegram", isDirectory: true)
        let database = root.appendingPathComponent("tdlib", isDirectory: true)
        let files = root.appendingPathComponent("files", isDirectory: true)
        try FileManager.default.createDirectory(at: database, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: files, withIntermediateDirectories: true)
        return (database.path, files.path)
    }

    private func loadCredentials() -> TelegramCredentials? {
        guard let url = Bundle.main.url(forResource: "TelegramConfig", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let raw = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let dictionary = raw as? [String: Any],
              let apiHash = dictionary["api_hash"] as? String,
              !apiHash.isEmpty,
              let apiId = TelegramJSON.intValue(dictionary["api_id"]),
              apiId > 0 else {
            return nil
        }
        return TelegramCredentials(apiId: apiId, apiHash: apiHash)
    }

    private func handleUpdate(_ data: Data) {
        guard let dictionary = TelegramJSON.object(from: data) else {
            return
        }
        DispatchQueue.main.async { [weak self] in
            guard let self = self,
                  let type = dictionary["@type"] as? String else {
                return
            }
            switch type {
            case "updateAuthorizationState":
                if let state = TelegramJSON.object(dictionary, "authorization_state") {
                    self.handleAuthorizationState(state)
                }
            case "updateNewMessage":
                if let messageDictionary = TelegramJSON.object(dictionary, "message"),
                   let message = TelegramParser.message(from: messageDictionary) {
                    self.upsertMessage(message)
                }
            case "updateChat":
                if let chatDictionary = TelegramJSON.object(dictionary, "chat"),
                   let chat = TelegramParser.chat(from: chatDictionary) {
                    self.upsertChat(chat)
                }
            case "updateChatLastMessage":
                guard let chatId = TelegramJSON.int64(dictionary, "chat_id") else {
                    return
                }
                if let messageDictionary = TelegramJSON.object(dictionary, "last_message"),
                   let message = TelegramParser.message(from: messageDictionary) {
                    self.upsertMessage(message)
                }
                self.refreshChat(chatId)
            case "updateChatTitle":
                guard let chatId = TelegramJSON.int64(dictionary, "chat_id"),
                      let title = TelegramJSON.string(dictionary, "title") else {
                    return
                }
                if let index = self.chats.firstIndex(where: { $0.id == chatId }) {
                    let chat = self.chats[index]
                    self.chats[index] = TelegramChat(
                        id: chat.id,
                        title: title,
                        lastMessage: chat.lastMessage,
                        unreadCount: chat.unreadCount
                    )
                    self.postChatsChanged()
                }
            default:
                break
            }
        }
    }

    private func handleAuthorizationState(_ state: [String: Any]) {
        let type = state["@type"] as? String ?? ""
        switch type {
        case "authorizationStateWaitTdlibParameters":
            setAuthorizationState(.loading)
            configureIfNeeded()
        case "authorizationStateWaitPhoneNumber":
            setAuthorizationState(.waitingForPhoneNumber)
        case "authorizationStateWaitCode":
            setAuthorizationState(.waitingForCode(
                phoneNumber: TelegramJSON.string(state, "phone_number")
            ))
        case "authorizationStateWaitPassword":
            setAuthorizationState(.waitingForPassword)
        case "authorizationStateWaitRegistration":
            setAuthorizationState(.waitingForRegistration)
        case "authorizationStateReady":
            setAuthorizationState(.ready)
            loadChats()
        case "authorizationStateWaitOtherDeviceConfirmation":
            setAuthorizationState(.unsupported("Confirm the login on another Telegram device."))
        case "authorizationStateWaitEmailAddress", "authorizationStateWaitEmailCode":
            setAuthorizationState(.unsupported("This account requires email authentication, which is not supported by this build."))
        case "authorizationStateWaitPremiumPurchase":
            setAuthorizationState(.unsupported("Telegram Premium purchase confirmation is required."))
        case "authorizationStateLoggingOut", "authorizationStateClosed":
            setAuthorizationState(.loading)
        default:
            setAuthorizationState(.unsupported("Unsupported Telegram authorization state: \(type)"))
        }
    }

    private func fetchChats(_ ids: [Int64]) {
        var fetched: [Int64: TelegramChat] = [:]
        let group = DispatchGroup()
        for id in ids {
            group.enter()
            request([
                "@type": "getChat",
                "chat_id": NSNumber(value: id)
            ]) { result in
                if case .success(let dictionary) = result,
                   let chat = TelegramParser.chat(from: dictionary) {
                    fetched[id] = chat
                }
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else {
                return
            }
            self.chats = ids.compactMap { fetched[$0] }
            self.postChatsChanged()
            self.finishChatLoad(nil)
        }
    }

    private func refreshChat(_ chatId: Int64) {
        request([
            "@type": "getChat",
            "chat_id": NSNumber(value: chatId)
        ]) { [weak self] result in
            if case .success(let dictionary) = result,
               let chat = TelegramParser.chat(from: dictionary) {
                self?.upsertChat(chat)
            }
        }
    }

    private func upsertChat(_ chat: TelegramChat) {
        if let index = chats.firstIndex(where: { $0.id == chat.id }) {
            chats[index] = chat
        } else {
            chats.append(chat)
        }
        chats.sort { lhs, rhs in
            let lhsDate = lhs.lastMessage?.date ?? .distantPast
            let rhsDate = rhs.lastMessage?.date ?? .distantPast
            if lhsDate == rhsDate {
                return lhs.id > rhs.id
            }
            return lhsDate > rhsDate
        }
        postChatsChanged()
    }

    private func upsertMessage(_ message: TelegramMessage) {
        var messages = messagesByChat[message.chatId] ?? []
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index] = message
        } else {
            messages.append(message)
        }
        messages.sort { lhs, rhs in
            if lhs.date == rhs.date {
                return lhs.id < rhs.id
            }
            return lhs.date < rhs.date
        }
        messagesByChat[message.chatId] = messages

        if let index = chats.firstIndex(where: { $0.id == message.chatId }),
           chats[index].lastMessage == nil || message.date >= chats[index].lastMessage!.date {
            let chat = chats[index]
            chats[index] = TelegramChat(
                id: chat.id,
                title: chat.title,
                lastMessage: message,
                unreadCount: chat.unreadCount
            )
            postChatsChanged()
        }
        postMessagesChanged(message.chatId)
    }

    private func request(_ object: [String: Any], completion: @escaping (Result<[String: Any], Swift.Error>) -> Void) {
        guard let client = client else {
            DispatchQueue.main.async {
                completion(.failure(TelegramServiceError(message: "Telegram client is not ready.")))
            }
            return
        }
        do {
            try client.send(query: TelegramJSONQuery(object: object)) { data in
                DispatchQueue.main.async {
                    guard let dictionary = TelegramJSON.object(from: data) else {
                        completion(.failure(TelegramServiceError(message: "Telegram returned an invalid response.")))
                        return
                    }
                    if let error = Self.tdlibError(from: dictionary) {
                        completion(.failure(error))
                    } else {
                        completion(.success(dictionary))
                    }
                }
            }
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
        }
    }

    private static func tdlibError(from dictionary: [String: Any]) -> TelegramServiceError? {
        guard dictionary["@type"] as? String == "error" else {
            return nil
        }
        return TelegramServiceError(
            message: TelegramJSON.string(dictionary, "message") ?? "Telegram request failed.",
            code: TelegramJSON.int(dictionary, "code")
        )
    }

    private func sanitized(_ error: Swift.Error) -> Swift.Error {
        guard let hash = credentials?.apiHash,
              !hash.isEmpty,
              let tdError = error as? TelegramServiceError else {
            return error
        }
        return TelegramServiceError(
            message: tdError.message.replacingOccurrences(of: hash, with: "[hidden]"),
            code: tdError.code
        )
    }

    private func friendlyError(_ error: Swift.Error) -> String {
        sanitized(error).localizedDescription
    }

    private func setAuthorizationState(_ state: TelegramAuthorizationState) {
        authorizationState = state
        NotificationCenter.default.post(name: .telegramAuthorizationDidChange, object: self)
    }

    private func postChatsChanged() {
        NotificationCenter.default.post(name: .telegramChatsDidChange, object: self)
    }

    private func postMessagesChanged(_ chatId: Int64) {
        NotificationCenter.default.post(
            name: .telegramMessagesDidChange,
            object: self,
            userInfo: ["chatId": NSNumber(value: chatId)]
        )
    }

    private func finishChatLoad(_ error: Swift.Error?) {
        isLoadingChats = false
        let callbacks = chatLoadCallbacks
        chatLoadCallbacks.removeAll()
        for callback in callbacks {
            callback(error)
        }
    }
}
