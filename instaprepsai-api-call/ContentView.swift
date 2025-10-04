//
//  ContentView.swift
//  instaprepsai-api-call
//
//  Created by Akshay-kardak on 04/10/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var apiService = APIService()
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Hello, World!")
                               .font(.largeTitle)
                               .foregroundColor(.blue)
                
                if apiService.isLoading {
                    ProgressView("Loading boards...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let errorMessage = apiService.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                        Text("Error")
                            .font(.headline)
                        Text(errorMessage)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        Button("Retry") {
                            apiService.fetchBoards()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(apiService.boards) { board in
                        BoardRowView(board: board)
                    }
                    .refreshable {
                        apiService.fetchBoards()
                    }
                }
            }
            .navigationTitle("InstaPrep Boards")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                apiService.fetchBoards()
            }
        }
    }
}

struct BoardRowView: View {
    let board: Board
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(board.board)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if let priority = board.priority {
                    Text("Priority: \(priority)")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .clipShape(Capsule())
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Created: \(formatDate(board.createdAt))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Updated: \(formatDate(board.updatedAt))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack {
                    Circle()
                        .fill(board.publish ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(board.publish ? "Published" : "Draft")
                        .font(.caption)
                        .foregroundColor(board.publish ? .green : .red)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: dateString) else {
            return dateString
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateStyle = .medium
        displayFormatter.timeStyle = .short
        return displayFormatter.string(from: date)
    }
}

#Preview {
    ContentView()
}
