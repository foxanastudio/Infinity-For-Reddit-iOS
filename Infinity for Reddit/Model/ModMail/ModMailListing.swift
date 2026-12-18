//
//  ModMailListing.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-04-09.
//

import Foundation
import SwiftyJSON

public class ModMailListing: NSObject {
    //var viewerId: String!
    var after: String?
    //var conversationIds: [String] = []
    //var conversations: [String: ModMailConversation] = [:]
    var conversations: [ModMailConversation] = []
    //var messages: [String: ModMailMessage] = [:]
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        //viewerId = json["viewerId"].stringValue
        //conversationIds = json["conversationIds"].arrayValue.map(\.stringValue)
        // The mod mail API doesn't return "after". The next page starts after the last conversation.
        
        for (_, conversationJson):(String, JSON) in json["conversations"] {
            do {
                //conversations[conversationId] = try ModMailConversation(fromJson: conversationJson)
                conversations.append(try ModMailConversation.parseConversation(
                    conversationJson: conversationJson,
                    messagesJSONObject: json["messages"],
                    modActionsJSONObject: "modActions"
                ))
            } catch {
                printInDebugOnly("Error parsing ModMailConversation: \(error.localizedDescription)")
            }
        }
        
        conversations = conversations.sorted {
            $0.lastUpdatedUtc > $1.lastUpdatedUtc
        }
        
        after = conversations.last?.id
        
//        for (messageId, messageJson):(String, JSON) in json["messages"] {
//            do {
//                messages[messageId] = try ModMailMessage(fromJson: messageJson)
//            } catch {
//                printInDebugOnly("Error parsing ModMailMessage: \(error.localizedDescription)")
//            }
//        }
    }
    
//    var orderedConversations: [ModMailConversation] {
//        conversationIds.compactMap { conversations[$0] }
//    }
    
//    func getLatestMessagePreview(for conversation: ModMailConversation) -> String {
//        ModMailListing.getLatestMessagePreview(for: conversation, messages: messages)
//    }
//    
//    static func getLatestMessagePreview(for conversation: ModMailConversation, messages: [String: ModMailMessage]) -> String {
//        for objectId in conversation.objIds.reversed() {
//            guard objectId.key == "messages", let message = messages[objectId.id] else {
//                continue
//            }
//            
//            let bodyMarkdown = message.bodyMarkdown.trimmingCharacters(in: .whitespacesAndNewlines)
//            if !bodyMarkdown.isEmpty {
//                return bodyMarkdown
//            }
//            
//            return message.body.trimmingCharacters(in: .whitespacesAndNewlines)
//        }
//        
//        return ""
//    }
}

public class ModMailConversation: NSObject, Identifiable {
    var id: String!
    var subject: String!
    var owner: ModMailOwner!
    var lastModUpdate: String!
    var participantSubreddit: JSON!
    var isHighlighted: Bool!
    var conversationType: String!
    var numMessages: Int!
    var authors: [ModMailAuthor]! = []
    var objIds: [ModMailObjectId]! = []
    var lastUpdated: String!
    var lastUpdatedUtc: Int64
    var isAuto: Bool!
    var legacyFirstMessageId: String!
    var isRepliable: Bool!
    var participant: ModMailAuthor!
    var lastUserUpdate: String!
    var state: Int!
    var lastUnread: String!
    var isInternal: Bool!
    
    var latestMessagePreview: String = ""
    var isRead: Bool
    var isUpdated = false
    var isArchived: Bool
    
    var modMailItems: [ModMailItem] = []
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        id = json["id"].stringValue
        subject = json["subject"].stringValue
        owner = (try? ModMailOwner(fromJson: json["owner"])) ?? ModMailOwner(localId: "", type: "", displayName: "")
        lastModUpdate = json["lastModUpdate"].string
        participantSubreddit = json["participantSubreddit"]
        isHighlighted = json["isHighlighted"].boolValue
        conversationType = json["conversationType"].stringValue
        numMessages = json["numMessages"].intValue
        authors = json["authors"].arrayValue.compactMap { try? ModMailAuthor(fromJson: $0) }
        objIds = json["objIds"].arrayValue.compactMap { try? ModMailObjectId(fromJson: $0) }
        lastUpdated = json["lastUpdated"].stringValue
        lastUpdatedUtc = lastUpdated.toEpochMilliForModMail()
        isAuto = json["isAuto"].boolValue
        legacyFirstMessageId = json["legacyFirstMessageId"].stringValue
        isRepliable = json["isRepliable"].boolValue
        participant = (try? ModMailAuthor(fromJson: json["participant"])) ?? ModMailAuthor(localName: "", isHidden: false)
        lastUserUpdate = json["lastUserUpdate"].stringValue
        state = json["state"].intValue
        lastUnread = json["lastUnread"].string
        isInternal = json["isInternal"].boolValue
        
        isRead = lastUnread == nil
        isArchived = state == 2
    }
    
    init(localId: String) {
        id = localId
        subject = ""
        owner = ModMailOwner(localId: "", type: "", displayName: "")
        lastModUpdate = nil
        participantSubreddit = nil
        isHighlighted = false
        conversationType = ""
        numMessages = 0
        lastUpdated = ""
        lastUpdatedUtc = 0
        isAuto = false
        legacyFirstMessageId = ""
        isRepliable = false
        participant = ModMailAuthor(localName: "", isHidden: false)
        lastUserUpdate = ""
        state = 0
        lastUnread = nil
        isInternal = false
        isRead = true
        isArchived = false
    }
    
    var participantDisplayNames: [ModMailParticipantDisplayName] {
        var participantDisplayNames: [ModMailParticipantDisplayName] = []
        if (participant.name ?? "").isEmpty, let subredditName = participantSubredditName {
            participantDisplayNames.append(ModMailParticipantDisplayName(name: "r/\(subredditName)", isSubreddit: true, isModerator: false))
        }
        
        for author in authors.filter({ $0.isOp == true }) + authors.filter({ $0.isOp != true }) {
            guard let name = author.name, !name.isEmpty, !participantDisplayNames.contains(where: { $0.name == "u/\(name)" }) else {
                continue
            }
            participantDisplayNames.append(ModMailParticipantDisplayName(name: "u/\(name)", isSubreddit: false, isModerator: author.isMod == true && author.isParticipant != true))
        }
        
        return participantDisplayNames
    }
    
    var participantSubredditName: String? {
        guard let subredditName = participantSubreddit?["name"].string, !subredditName.isEmpty else {
            return nil
        }
        return subredditName
    }
    
    static func parseConversation(
        conversationJson: JSON,
        messagesJSONObject: JSON,
        modActionsJSONObject: JSON
    ) throws -> ModMailConversation {
        var conversation = try ModMailConversation(fromJson: conversationJson)

        for objId in conversation.objIds {
            guard let key = objId.key, let id = objId.id else {
                continue
            }

            do {
                if key == "messages" {
                    let messageJSON = messagesJSONObject[id]
                    let message = try ModMailMessage(fromJson: messageJSON)
                    conversation.modMailItems.append(message)
                } else if key == "modActions" {
                    let actionJSON = modActionsJSONObject[id]
                    if let action = try? ModMailAction(fromJson: actionJSON) {
                        conversation.modMailItems.append(action)
                    }
                }
            } catch {
                print("Failed to parse ModMailItem \(id): \(error)")
                continue
            }
        }

        conversation.isArchived = conversation.state == 2
        conversation.isRead = conversation.lastUnread == nil

        return conversation
    }
    
    func getLatestMessagePreview() -> String {
        ModMailConversation.getLatestMessagePreview(for: self)
    }
    
    static func getLatestMessagePreview(for conversation: ModMailConversation) -> String {
        guard !conversation.modMailItems.isEmpty else {
            return ""
        }
        
        switch conversation.modMailItems.last {
        case let modMailMessage as ModMailMessage:
            return modMailMessage.bodyMarkdown
        case let modMailAction as ModMailAction:
            return modMailAction.actionType.getDescription(author: AccountViewModel.shared.account.username)
        default:
            return ""
        }
//        for objectId in conversation.objIds.reversed() {
//            guard objectId.key == "messages", let message = messages[objectId.id] else {
//                continue
//            }
//            
//            let bodyMarkdown = message.bodyMarkdown.trimmingCharacters(in: .whitespacesAndNewlines)
//            if !bodyMarkdown.isEmpty {
//                return bodyMarkdown
//            }
//            
//            return message.body.trimmingCharacters(in: .whitespacesAndNewlines)
//        }
//        
//        return ""
    }
}

struct ModMailParticipantDisplayName {
    let name: String
    let isSubreddit: Bool
    let isModerator: Bool
}

public class ModMailOwner: NSObject {
    var id: String!
    var type: String!
    var displayName: String!
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        id = json["id"].stringValue
        type = json["type"].stringValue
        displayName = json["displayName"].stringValue
    }
    
    init(localId: String, type: String, displayName: String) {
        id = localId
        self.type = type
        self.displayName = displayName
    }
}

public class ModMailAuthor: NSObject {
    var id: Int64!
    var name: String!
    var isAdmin: Bool!
    var isDeleted: Bool!
    var isHidden: Bool!
    var isApproved: Bool!
    var isParticipant: Bool!
    var isMod: Bool!
    var isOp: Bool!
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        id = json["id"].int64Value
        name = json["name"].stringValue
        isAdmin = json["isAdmin"].boolValue
        isDeleted = json["isDeleted"].boolValue
        isHidden = json["isHidden"].boolValue
        isApproved = json["isApproved"].boolValue
        isParticipant = json["isParticipant"].boolValue
        isMod = json["isMod"].boolValue
        isOp = json["isOp"].boolValue
    }
    
    init(localName: String, isHidden: Bool) {
        id = 0
        name = localName
        isAdmin = false
        isDeleted = false
        self.isHidden = isHidden
        isApproved = false
        isParticipant = false
        isMod = true
        isOp = false
    }
}

protocol ModMailItem {
    var id: String { get }
}

public class ModMailMessage: NSObject, ModMailItem {
    var id: String
    var body: String!
    var bodyMarkdown: String!
    var date: String!
    var dateUtc: Int64
    var isInternal: Bool!
    var author: ModMailAuthor!
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        id = json["id"].stringValue
        body = json["body"].stringValue
        bodyMarkdown = json["bodyMarkdown"].stringValue
        date = json["date"].stringValue
        dateUtc = date.toEpochMilliForModMail()
        isInternal = json["isInternal"].boolValue
        author = try ModMailAuthor(fromJson: json["author"])
    }
    
    init(localId: String, body: String, authorName: String, isInternal: Bool, isAuthorHidden: Bool) {
        id = localId
        self.body = body
        bodyMarkdown = body
        date = ISO8601DateFormatter().string(from: Date())
        dateUtc = Int64(Date().timeIntervalSince1970)
        self.isInternal = isInternal
        author = ModMailAuthor(localName: authorName, isHidden: isAuthorHidden)
    }
    
    var displayBody: String {
        let bodyMarkdown = bodyMarkdown.trimmingCharacters(in: .whitespacesAndNewlines)
        if !bodyMarkdown.isEmpty {
            return bodyMarkdown
        }
        
        return body.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

public class ModMailAction: NSObject, ModMailItem {
    let date: String
    let actionType: ModMailActionType
    let id: String
    let author: ModMailAuthor

    var dateUTC: Int64
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        id = json["id"].stringValue
        date = json["date"].stringValue
        
        let actionTypeCode = json["actionTypeId"].intValue
        actionType = ModMailActionType.fromCode(actionTypeCode)
        
        author = try ModMailAuthor(fromJson: json["author"])
        
        dateUTC = date.toEpochMilliForModMail()
    }

    enum CodingKeys: String, CodingKey {
        case date
        case actionType = "actionTypeId"
        case id
        case author
    }
}

enum ModMailActionType: Int, Codable {
    case highlight = 0
    case unHighlight = 1
    case archive = 2
    case unArchive = 3
    case reportedToAdmins = 4
    case mute = 5
    case unMute = 6
    case banned = 7
    case unbanned = 8
    case approved = 9
    case disapproved = 10
    case filtered = 11
    case unfiltered = 12
    case unknown = -1

    func getDescription(author: String?) -> String {
        let author = author == nil ? "Unknown User" : "u/\(author!)"
        switch self {
        case .highlight:
            return "Highlighted by \(author)."
        case .unHighlight:
            return "Unhighlighted by \(author)."
        case .archive:
            return "Archived by \(author)."
        case .unArchive:
            return "Unarchived by \(author)."
        case .reportedToAdmins:
            return "Reported to admins by \(author)."
        case .mute:
            return "Muted by \(author)."
        case .unMute:
            return "Unmuted by \(author)."
        case .banned:
            return "Banned by \(author)."
        case .unbanned:
            return "Unbanned by \(author)."
        case .approved:
            return "Approved by \(author)."
        case .disapproved:
            return "Disapproved by \(author)."
        case .filtered:
            return "Filtered by \(author)."
        case .unfiltered:
            return "Unfiltered by \(author)."
        case .unknown:
            return "Unknown action by \(author)."
        }
    }

    static func fromCode(_ code: Int) -> ModMailActionType {
        return ModMailActionType(rawValue: code) ?? .unknown
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let code = (try? container.decode(Int.self)) ?? -1

        self = ModMailActionType.fromCode(code)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public class ModMailObjectId: NSObject {
    var id: String!
    var key: String!
    
    init(fromJson json: JSON!) throws {
        if json.isEmpty {
            throw JSONError.invalidData
        }
        
        id = json["id"].stringValue
        key = json["key"].stringValue
    }
    
    init(localMessageId: String) {
        id = localMessageId
        key = "messages"
    }
}

//private enum ModMailDateParser {
//    private static let formatter: DateFormatter = {
//        let formatter = DateFormatter()
//        formatter.locale = Locale(identifier: "en_US_POSIX")
//        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ"
//        return formatter
//    }()
//    
//    static func parseSeconds(from string: String) -> Int64 {
//        guard !string.isEmpty, let date = formatter.date(from: string) else {
//            return 0
//        }
//        
//        return Int64(date.timeIntervalSince1970)
//    }
//}
