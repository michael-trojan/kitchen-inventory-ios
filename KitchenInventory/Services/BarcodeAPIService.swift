//
//  BarcodeAPIService.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

class BarcodeAPIService: ObservableObject {
  static let shared = BarcodeAPIService()

  private let openFoodFacts = OpenFoodFactsProvider()
  private let upcDatabase = UPCDatabaseProvider()
  private var cache: [String: APIProduct] = [:]

  private init() {}

  func lookupProduct(barcode: String) async -> APIProduct? {
    // Check cache first
    if let cachedProduct = cache[barcode] {
      return cachedProduct
    }

    // Try Open Food Facts first (better for food items)
    if let product = await tryProvider(openFoodFacts, barcode: barcode) {
      cache[barcode] = product
      return product
    }

    // Fallback to UPC Database
    if let product = await tryProvider(upcDatabase, barcode: barcode) {
      cache[barcode] = product
      return product
    }

    return nil
  }

  private func tryProvider(_ provider: ProductAPIProvider, barcode: String) async -> APIProduct? {
    do {
      return try await provider.lookupProduct(barcode: barcode)
    } catch {
      print("Provider \(type(of: provider)) failed: \(error.localizedDescription)")
      return nil
    }
  }

  func clearCache() {
    cache.removeAll()
  }
}

