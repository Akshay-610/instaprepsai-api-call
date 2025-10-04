//
//  Board.swift
//  instaprepsai-api-call
//
//  Created by Akshay-kardak on 04/10/25.
//

import Foundation

struct Board: Codable, Identifiable {
    let id: Int
    let board: String
    let createdAt: String
    let updatedAt: String
    let priority: Int?
    let publish: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, board, priority, publish
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

