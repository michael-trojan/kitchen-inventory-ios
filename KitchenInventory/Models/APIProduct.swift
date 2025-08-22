//
//  APIProduct.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

struct APIProduct {
  let barcode: String
  let name: String
  let brand: String?
  let category: String?
  let imageURL: String?
  let ingredients: String?
  let nutritionFacts: NutritionFacts?
  let source: APISource

  enum APISource {
    case openFoodFacts
    case upcDatabase
    case manual
  }
}

struct NutritionFacts {
  let calories: Double?
  let fat: Double?
  let saturatedFat: Double?
  let carbohydrates: Double?
  let sugar: Double?
  let protein: Double?
  let salt: Double?
  let fiber: Double?
}

extension APIProduct {
  func toItem() -> Item {
    let mappedCategory = mapToLocalCategory(category)

    return Item(
      name: fullProductName,
      barcode: barcode,
      quantity: 1,
      category: mappedCategory,
      expirationDate: nil,
      notes: ingredients
    )
  }

  var fullProductName: String {
    if let brand = brand, !brand.isEmpty {
      return "\(brand) \(name)"
    }
    return name
  }

  private func mapToLocalCategory(_ apiCategory: String?) -> String {
    guard let apiCategory = apiCategory?.lowercased() else {
      return "Uncategorized"
    }

    if apiCategory.contains("dairy") || apiCategory.contains("milk") || apiCategory.contains("cheese") {
      return "Dairy"
    } else if apiCategory.contains("meat") || apiCategory.contains("fish") || apiCategory.contains("seafood") {
      return "Meat & Seafood"
    } else if apiCategory.contains("produce") || apiCategory.contains("fruit") || apiCategory.contains("vegetable") {
      return "Produce"
    } else if apiCategory.contains("bakery") || apiCategory.contains("bread") {
      return "Bakery"
    } else if apiCategory.contains("frozen") {
      return "Frozen"
    } else if apiCategory.contains("beverage") || apiCategory.contains("drink") {
      return "Beverages"
    } else if apiCategory.contains("snack") {
      return "Snacks"
    } else if apiCategory.contains("condiment") || apiCategory.contains("sauce") {
      return "Condiments"
    } else if apiCategory.contains("spice") || apiCategory.contains("seasoning") {
      return "Spices"
    } else {
      return "Pantry"
    }
  }
}

