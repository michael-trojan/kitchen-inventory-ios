//
//  OpenFoodFactsResponse.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

struct OpenFoodFactsResponse: Codable {
  let status: Int
  let statusVerbose: String?
  let product: OpenFoodFactsProduct?

  enum CodingKeys: String, CodingKey {
    case status
    case statusVerbose = "status_verbose"
    case product
  }
}

struct OpenFoodFactsProduct: Codable {
  let id: String?
  let productName: String?
  let genericName: String?
  let brands: String?
  let categories: String?
  let imageUrl: String?
  let imageFrontUrl: String?
  let imageFrontSmallUrl: String?
  let ingredients: String?
  let ingredientsText: String?
  let nutriments: OpenFoodFactsNutriments?
  let nutritionGrades: String?
  let novaGroup: Int?

  enum CodingKeys: String, CodingKey {
    case id = "_id"
    case productName = "product_name"
    case genericName = "generic_name"
    case brands
    case categories
    case imageUrl = "image_url"
    case imageFrontUrl = "image_front_url"
    case imageFrontSmallUrl = "image_front_small_url"
    case ingredients = "ingredients_text_en"
    case ingredientsText = "ingredients_text"
    case nutriments
    case nutritionGrades = "nutrition_grades"
    case novaGroup = "nova_group"
  }
}

struct OpenFoodFactsNutriments: Codable {
  let energyKcal100g: Double?
  let fat100g: Double?
  let saturatedFat100g: Double?
  let carbohydrates100g: Double?
  let sugars100g: Double?
  let proteins100g: Double?
  let salt100g: Double?
  let sodium100g: Double?
  let fiber100g: Double?

  enum CodingKeys: String, CodingKey {
    case energyKcal100g = "energy-kcal_100g"
    case fat100g = "fat_100g"
    case saturatedFat100g = "saturated-fat_100g"
    case carbohydrates100g = "carbohydrates_100g"
    case sugars100g = "sugars_100g"
    case proteins100g = "proteins_100g"
    case salt100g = "salt_100g"
    case sodium100g = "sodium_100g"
    case fiber100g = "fiber_100g"
  }
}

extension OpenFoodFactsResponse {
  func toAPIProduct(barcode: String) -> APIProduct? {
    guard status == 1, let product = product else {
      return nil
    }

    let name = product.productName ?? product.genericName ?? "Unknown Product"

    let nutrition = product.nutriments.map { nutriments in
      NutritionFacts(
        calories: nutriments.energyKcal100g,
        fat: nutriments.fat100g,
        saturatedFat: nutriments.saturatedFat100g,
        carbohydrates: nutriments.carbohydrates100g,
        sugar: nutriments.sugars100g,
        protein: nutriments.proteins100g,
        salt: nutriments.salt100g,
        fiber: nutriments.fiber100g
      )
    }

    let imageURL = product.imageFrontUrl ?? product.imageFrontSmallUrl ?? product.imageUrl
    let ingredients = product.ingredients ?? product.ingredientsText

    return APIProduct(
      barcode: barcode,
      name: name,
      brand: product.brands,
      category: product.categories,
      imageURL: imageURL,
      ingredients: ingredients,
      nutritionFacts: nutrition,
      source: .openFoodFacts
    )
  }
}

