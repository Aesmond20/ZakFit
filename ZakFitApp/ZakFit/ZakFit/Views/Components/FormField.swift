//
//  FormField.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import SwiftUI

struct FormField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var error: String? = nil
    var hint: String? = nil
    var isSecure = false
    var contentType: UITextContentType? = nil
    var keyboard: UIKeyboardType = .default

    @FocusState private var isFocused: Bool
    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: AppToken.fieldLabelSpacing) {
            Text(label)
                .font(AppFont.subheadline)
                .foregroundStyle(Color(.ink))

            HStack(spacing: AppToken.buttonIconSpacing) {
                input
                if isSecure {
                    Button {
                        isRevealed.toggle()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .foregroundStyle(Color(.textSecondary))
                            .frame(width: AppToken.minimumTapSize, height: AppToken.minimumTapSize)
                    }
                    .accessibilityLabel(isRevealed ? "Masquer le mot de passe" : "Afficher le mot de passe")
                }
            }
            .padding(.leading, AppToken.fieldHorizontalPadding)
            .padding(.trailing, isSecure ? AppToken.Primitive.spacing1 : AppToken.fieldHorizontalPadding)
            .frame(height: AppToken.fieldHeight)
            .background(Color(.card), in: .rect(cornerRadius: AppToken.fieldCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppToken.fieldCornerRadius, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: AppToken.borderWidth)
            }
            .contentShape(.rect)
            .onTapGesture { isFocused = true }

            if let error {
                Text(error)
                    .font(AppFont.footnote)
                    .foregroundStyle(Color(.danger))
            } else if let hint {
                Text(hint)
                    .font(AppFont.footnote)
                    .foregroundStyle(Color(.textSecondary))
            }
        }
    }

    /// SecureField ou TextField selon l'œil, avec le placeholder en gris clair.
    @ViewBuilder
    private var input: some View {
        let prompt = Text(placeholder).foregroundStyle(Color(.textTertiary))
        Group {
            if isSecure && !isRevealed {
                SecureField("", text: $text, prompt: prompt)
            } else {
                TextField("", text: $text, prompt: prompt)
            }
        }
        .font(AppFont.body)
        .foregroundStyle(Color(.ink))
        .textContentType(contentType)
        .keyboardType(keyboard)
        .textInputAutocapitalization(isSecure || keyboard == .emailAddress ? .never : .words)
        .autocorrectionDisabled(isSecure || keyboard == .emailAddress)
        .focused($isFocused)
    }

    private var borderColor: Color {
        if error != nil { return Color(.danger) }
        return isFocused ? Color(.ink) : .clear
    }
}
