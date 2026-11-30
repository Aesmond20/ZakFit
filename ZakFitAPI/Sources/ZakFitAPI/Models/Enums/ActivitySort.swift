//
//  ActivitySort.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

/// Critère de tri de GET /activities
enum ActivitySort: String, Codable {
    case date
    case type
    case duration
    
    /// Sens par défaut : les plus récentes et les plus longues d'abord, les types de A à Z
    var defaultDirection: SortDirection {
        self == .type
        ? .asc
        : .desc
    }
}
