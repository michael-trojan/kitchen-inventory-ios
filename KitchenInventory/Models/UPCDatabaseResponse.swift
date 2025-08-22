//
//  UPCDatabaseResponse.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

struct UPCDatabaseResponse: Codable {
  let success: Bool?
  let barcode: String?
  let title: String?
  let alias: String?
  let description: String?
  let brand: String?
  let manufacturer: String?
  let category: String?
  let images: [String]?
  let error: String?
}

extension UPCDatabaseResponse {
  func toAPIProduct() -> APIProduct? {
    guard success == true || success == nil,
          let title = title,
          let barcode = barcode else {
      return nil
    }

    let name = alias ?? title
    let brand = self.brand ?? manufacturer
    let imageURL = images?.first

    return APIProduct(
      barcode: barcode,
      name: name,
      brand: brand,
      category: category,
      imageURL: imageURL,
      ingredients: description,
      nutritionFacts: nil,
      source: .upcDatabase
    )
  }
}

