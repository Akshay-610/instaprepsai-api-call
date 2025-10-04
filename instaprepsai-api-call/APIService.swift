//
//  APIService.swift
//  instaprepsai-api-call
//
//  Created by Akshay-kardak on 04/10/25.
//

import Foundation
import Combine

class APIService: ObservableObject {
    @Published var boards: [Board] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let baseURL = "https://staging.instapreps.com/api/board"
    private let fallbackURL = "http://staging.instapreps.com/api/board"
    
    func fetchBoards() {
        isLoading = true
        errorMessage = nil
        
        // Try HTTPS first
        fetchFromURL(baseURL)
    }
    
    private func fetchFromURL(_ urlString: String) {
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL: \(urlString)"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    // Check if it's an ATS error and try HTTP fallback
                    if error.localizedDescription.contains("App Transport Security") && urlString == self?.baseURL {
                        // Try HTTP fallback
                        self?.fetchFromURL(self?.fallbackURL ?? "")
                        return
                    } else if error.localizedDescription.contains("App Transport Security") {
                        self?.errorMessage = "Connection blocked by App Transport Security. Please check your network settings or contact support."
                    } else {
                        self?.errorMessage = "Network error: \(error.localizedDescription)"
                    }
                    return
                }
                
                guard let data = data else {
                    self?.errorMessage = "No data received"
                    return
                }
                
                do {
                    let boards = try JSONDecoder().decode([Board].self, from: data)
                    self?.boards = boards
                } catch {
                    self?.errorMessage = "Failed to decode data: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
}
