//
//  ProductAPIProvider.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

protocol ProductAPIProvider {
  func lookupProduct(barcode: String) async throws -> APIProduct?
}

enum APIError: LocalizedError {
  case invalidURL
  case noData
  case decodingError
  case networkError(String)
  case productNotFound

  var errorDescription: String? {
    switch self {
      case .invalidURL:
        return "Invalid URL"
      case .noData:
        return "No data received"
      case .decodingError:
        return "Failed to decode response"
      case .networkError(let message):
        return "Network error: \(message)"
      case .productNotFound:
        return "Product not found"
    }
  }
}

