//
//  RegisterRequest.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

/// POST /auth/register
struct RegisterRequest: Encodable {
    let firstName: String
    let lastName: String
    let email: String
    let password: String
    let confirmPassword: String
}
