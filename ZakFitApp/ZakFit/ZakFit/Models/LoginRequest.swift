//
//  LoginRequest.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

/// POST /auth/login
struct LoginRequest: Encodable {
    let email: String
    let password: String
}
