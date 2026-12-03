//
//  APIClient.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

/// Point d'accès unique à l'API Vapor.
final class APIClient {
    static let shared = APIClient()

    private let baseURL = URL(string: "http://127.0.0.1:8080")!
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    var onUnauthorized: (() -> Void)?

    init(session: URLSession = .shared) {
        self.session = session

        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    // MARK: - Requêtes
    func get<Response: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> Response {
        let request = try makeRequest(path, method: .get, query: query)
        return try decode(try await send(request))
    }

    func post<Body: Encodable, Response: Decodable>(_ path: String, body: Body) async throws -> Response {
        let request = try makeRequest(path, method: .post, body: try encoder.encode(body))
        return try decode(try await send(request))
    }

    func put<Body: Encodable, Response: Decodable>(_ path: String, body: Body) async throws -> Response {
        let request = try makeRequest(path, method: .put, body: try encoder.encode(body))
        return try decode(try await send(request))
    }

    func delete(_ path: String) async throws {
        let request = try makeRequest(path, method: .delete)
        _ = try await send(request)
    }

    // MARK: - Construction et envoi
    private func makeRequest(
        _ path: String,
        method: HTTPMethod,
        query: [URLQueryItem] = [],
        body: Data? = nil
    ) throws -> URLRequest {
        var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)
        if !query.isEmpty {
            components?.queryItems = query
        }
        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token = KeychainStore.readToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func send(_ request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.network
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.network
        }
        guard (200..<300).contains(http.statusCode) else {
            let reason = (try? decoder.decode(APIErrorResponse.self, from: data))?.reason ?? ""
            // Un 401 alors qu'on a envoyé un token = session expirée : on prévient la session.
            if http.statusCode == 401, request.value(forHTTPHeaderField: "Authorization") != nil {
                onUnauthorized?()
            }
            throw APIError.server(status: http.statusCode, reason: reason)
        }
        return data
    }

    private func decode<Response: Decodable>(_ data: Data) throws -> Response {
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}
