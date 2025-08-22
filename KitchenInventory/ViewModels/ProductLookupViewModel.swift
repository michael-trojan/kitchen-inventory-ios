//
//  ProductLookupViewModel.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation
import SwiftUI

@MainActor
class ProductLookupViewModel: ObservableObject {
  @Published var isLoading = false
  @Published var apiProduct: APIProduct?
  @Published var error: String?
  @Published var showError = false

  private let apiService = BarcodeAPIService.shared

  func lookupProduct(barcode: String) async {
    isLoading = true
    error = nil
    apiProduct = nil

    do {
      if let product = await apiService.lookupProduct(barcode: barcode) {
        withAnimation {
          self.apiProduct = product
        }
      } else {
        self.error = "Product not found. Please enter details manually."
        self.showError = true
      }
    }

    isLoading = false
  }

  func reset() {
    apiProduct = nil
    error = nil
    showError = false
    isLoading = false
  }
}

