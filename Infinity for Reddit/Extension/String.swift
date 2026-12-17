//
//  String.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-06-24.
//

import Foundation

extension String {
    func matches(_ pattern: String) -> Bool {
        return self.range(of: pattern, options: .regularExpression) != nil
    }
    
    func substring(from index: Int) -> String {
        guard index < count else {
            return ""
        }
        
        let start = self.index(startIndex, offsetBy: index)
        return String(self[start...])
    }
    
    func substring(to index: Int) -> String {
        guard index < count else {
            return self
        }
        
        let end = self.index(startIndex, offsetBy: index)
        return String(self[...end])
    }
    
    var capitalizedFirst: String {
        guard let first = first else { return self }
        return first.uppercased() + dropFirst()
    }
    
    func inserting(_ new: String, at index: Int) -> String {
        let i = self.index(self.startIndex, offsetBy: index)
        return String(self[..<i]) + new + String(self[i...])
    }
    
    func ensureHTTPS() -> String {
        guard var components = URLComponents(string: self) else {
            return self
        }

        if components.scheme?.lowercased() == "http" {
            components.scheme = "https"
        }

        return components.string ?? self
    }
    
    func toEpochMilliForModMail() -> Int64 {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        // First format: yyyy-MM-dd'T'HH:mm:ss.SSSSSSxx
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ"
        
        if let date = formatter.date(from: self) {
            return Int64(date.timeIntervalSince1970 * 1000)
        }
        
        // Second format: yyyy-MM-dd'T'HH:mm:ss.SSSSSSxxx
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSXXX"
        
        if let date = formatter.date(from: self) {
            return Int64(date.timeIntervalSince1970 * 1000)
        }
        
        return 0
    }
}
