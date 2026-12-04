//
//  UserService.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct UserService {
    private let client = APIClient.shared

    func updateMe(_ body: UpdateUserRequest) async throws -> User {
        try await client.put("users/me", body: body)
    }
}
