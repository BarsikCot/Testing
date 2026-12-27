import Foundation
import TDLibKit

/// A small TdQuery adapter. TDLibKit supplies the @extra value used to route
/// the response to the completion handler.
struct TelegramJSONQuery: TdQuery {
    let object: [String: Any]

    func make(with extra: String?) throws -> Data {
        var object = self.object
        if let extra = extra {
            object["@extra"] = extra
        }
        return try JSONSerialization.data(withJSONObject: object)
    }
}

enum TelegramJSON {
    static func object(from data: Data) -> [String: Any]? {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let dictionary = object as? [String: Any] else {
            return nil
        }
        return dictionary
    }

    static func object(_ dictionary: [String: Any], _ key: String) -> [String: Any]? {
        dictionary[key] as? [String: Any]
    }

    static func string(_ dictionary: [String: Any], _ key: String) -> String? {
        dictionary[key] as? String
    }

    static func int(_ dictionary: [String: Any], _ key: String) -> Int? {
        intValue(dictionary[key])
    }

    static func int64(_ dictionary: [String: Any], _ key: String) -> Int64? {
        int64Value(dictionary[key])
    }

    static func bool(_ dictionary: [String: Any], _ key: String) -> Bool? {
        if let value = dictionary[key] as? Bool {
            return value
        }
        if let value = dictionary[key] as? NSNumber {
            return value.boolValue
        }
        return nil
    }

    static func array(_ dictionary: [String: Any], _ key: String) -> [Any]? {
        dictionary[key] as? [Any]
    }

    static func intValue(_ value: Any?) -> Int? {
        if let number = value as? NSNumber {
            return number.intValue
        }
        if let value = value as? Int {
            return value
        }
        if let value = value as? String {
            return Int(value)
        }
        return nil
    }

    static func int64Value(_ value: Any?) -> Int64? {
        if let number = value as? NSNumber {
            return number.int64Value
        }
        if let value = value as? Int64 {
            return value
        }
        if let value = value as? Int {
            return Int64(value)
        }
        if let value = value as? String {
            return Int64(value)
        }
        return nil
    }
}
