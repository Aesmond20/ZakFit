//
//  AppStyle.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

extension View {
    func cardStyle() -> some View {
        padding(AppToken.cardPadding)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
    }

    /// Carte qui contient des lignes (`ListRow`) : chaque ligne porte déjà son espace vertical,
    /// la carte n'en ajoute qu'un peu, pour que l'espace soit le même au bord et entre deux lignes.
    func listCardStyle() -> some View {
        padding(.horizontal, AppToken.cardPadding)
            .padding(.vertical, AppToken.listCardVerticalPadding)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
    }

    /// Carte qui finit par une action (`CardActionRow`) : padding sur les côtés seulement,
    /// le contenu du haut porte son propre padding vertical et l'action a le sien.
    func actionCardStyle() -> some View {
        padding(.horizontal, AppToken.cardPadding)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.cardCornerRadius, style: .continuous))
    }
}
