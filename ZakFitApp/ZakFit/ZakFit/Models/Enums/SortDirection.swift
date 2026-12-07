//
//  SortDirection.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

enum SortDirection: String, CaseIterable, Identifiable {
    case asc
    case desc

    var id: Self { self }

    func label(for sort: ActivitySort) -> String {
        switch (sort, self) {
        case (.date, .desc): "Plus récentes"
        case (.date, .asc): "Plus anciennes"
        case (.type, .asc): "A → Z"
        case (.type, .desc): "Z → A"
        case (.duration, .desc): "Plus longues"
        case (.duration, .asc): "Plus courtes"
        }
    }
}
