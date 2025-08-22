//
//  OpenFoodFactsProvider.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

class OpenFoodFactsProvider: ProductAPIProvider {
  private let baseURL = "https://world.openfoodfacts.org/api/v2/product"
  private let session: URLSession

  init(session: URLSession = .shared) {
    self.session = session
  }

  func lookupProduct(barcode: String) async throws -> APIProduct? {
    guard let url = URL(string: "\(baseURL)/\(barcode)") else {
      throw APIError.invalidURL
    }

    do {
      let (data, response) = try await session.data(from: url)

      guard let httpResponse = response as? HTTPURLResponse else {
        throw APIError.networkError("Invalid response")
      }

      guard httpResponse.statusCode == 200 else {
        if httpResponse.statusCode == 404 {
          throw APIError.productNotFound
        }
        throw APIError.networkError("Status code: \(httpResponse.statusCode)")
      }

      let decoder = JSONDecoder()
      let offResponse = try decoder.decode(OpenFoodFactsResponse.self, from: data)

      return offResponse.toAPIProduct(barcode: barcode)

    } catch let error as DecodingError {
      print("Decoding error: \(error)")
      throw APIError.decodingError
    } catch let error as APIError {
      throw error
    } catch {
      throw APIError.networkError(error.localizedDescription)
    }
  }
}

