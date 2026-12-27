import Foundation

enum TelegramParser {
    static func chat(from dictionary: [String: Any]) -> TelegramChat? {
        guard let id = TelegramJSON.int64(dictionary, "id") else {
            return nil
        }
        let lastMessage = TelegramJSON.object(dictionary, "last_message")
            .flatMap { TelegramParser.message(from: $0) }
        return TelegramChat(
            id: id,
            title: TelegramJSON.string(dictionary, "title") ?? "Chat",
            lastMessage: lastMessage,
            unreadCount: TelegramJSON.int(dictionary, "unread_count") ?? 0
        )
    }

    static func message(from dictionary: [String: Any]) -> TelegramMessage? {
        guard let id = TelegramJSON.int64(dictionary, "id"),
              let chatId = TelegramJSON.int64(dictionary, "chat_id") else {
            return nil
        }
        let content = TelegramJSON.object(dictionary, "content")
        let sendingState = TelegramJSON.object(dictionary, "sending_state")?["@type"] as? String
        return TelegramMessage(
            id: id,
            chatId: chatId,
            text: text(from: content) ?? "Message",
            date: Date(timeIntervalSince1970: TimeInterval(TelegramJSON.int(dictionary, "date") ?? 0)),
            isOutgoing: TelegramJSON.bool(dictionary, "is_outgoing") ?? false,
            sendingState: sendingState
        )
    }

    private static func text(from content: [String: Any]?) -> String? {
        guard let content = content else {
            return nil
        }
        let type = content["@type"] as? String
        if type == "messageText" {
            return formattedText(content["text"])
        }
        if let caption = formattedText(content["caption"]) {
            return caption
        }
        switch type {
        case "messagePhoto": return "Photo"
        case "messageVideo": return "Video"
        case "messageAnimation": return "Animation"
        case "messageVoiceNote": return "Voice message"
        case "messageAudio": return "Audio"
        case "messageDocument": return "Document"
        case "messageSticker": return "Sticker"
        case "messageVideoNote": return "Video message"
        case "messageLocation": return "Location"
        case "messageVenue": return "Venue"
        case "messageContact": return "Contact"
        case "messagePoll": return "Poll"
        case "messageService": return "Service message"
        default: return nil
        }
    }

    private static func formattedText(_ value: Any?) -> String? {
        if let string = value as? String {
            return string
        }
        if let dictionary = value as? [String: Any] {
            return dictionary["text"] as? String
        }
        return nil
    }
}
