//
//  Item.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation
import SwiftData

@Model
final class Item {
  var id: UUID
  var name: String
  var barcode: String?
  var quantity: Int
  var category: String
  var dateAdded: Date
  var expirationDate: Date?
  var notes: String?
  var imageData: Data?

  init(
    name: String,
    barcode: String? = nil,
    quantity: Int = 1,
    category: String = "Uncategorized",
    expirationDate: Date? = nil,
    notes: String? = nil,
    imageData: Data? = nil
  ) {
    self.id = UUID()
    self.name = name
    self.barcode = barcode
    self.quantity = quantity
    self.category = category
    self.dateAdded = Date()
    self.expirationDate = expirationDate
    self.notes = notes
    self.imageData = imageData
  }
}

extension Item {
  static var categories: [String] {
    [
      "Produce",
      "Dairy",
      "Meat & Seafood",
      "Bakery",
      "Frozen",
      "Pantry",
      "Beverages",
      "Snacks",
      "Condiments",
      "Spices",
      "Other"
    ]
  }

  var isExpired: Bool {
    guard let expirationDate = expirationDate else { return false }
    return expirationDate < Date()
  }

  var isExpiringSoon: Bool {
    guard let expirationDate = expirationDate else { return false }
    let threeDaysFromNow = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
    return expirationDate < threeDaysFromNow && !isExpired
  }
}

