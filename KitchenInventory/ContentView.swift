//
//  ContentView.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
  @State private var selectedTab = 0

  var body: some View {
    TabView(selection: $selectedTab) {
      ItemListView()
        .tabItem {
          Label("Inventory", systemImage: "list.bullet")
        }
        .tag(0)

      QuickScanView()
        .tabItem {
          Label("Quick Scan", systemImage: "barcode.viewfinder")
        }
        .tag(1)

      SettingsView()
        .tabItem {
          Label("Settings", systemImage: "gear")
        }
        .tag(2)
    }
  }
}

struct QuickScanView: View {
  @Environment(\.modelContext) private var modelContext
  @State private var showingScanner = false
  @State private var lastScannedBarcode: BarcodeData?
  @State private var showingAddItem = false

  var body: some View {
    NavigationStack {
      VStack(spacing: 30) {
        Image(systemName: "barcode.viewfinder")
          .font(.system(size: 80))
          .foregroundColor(.accentColor)

        Text("Quick Scan")
          .font(.largeTitle)
          .bold()

        Text("Quickly add items to your inventory by scanning their barcodes")
          .multilineTextAlignment(.center)
          .foregroundColor(.secondary)
          .padding(.horizontal)

        Button(action: { showingScanner = true }) {
          Label("Start Scanning", systemImage: "camera.fill")
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.accentColor)
            .cornerRadius(10)
        }
        .padding(.horizontal)

        if let barcode = lastScannedBarcode {
          VStack(spacing: 10) {
            Text("Last Scanned")
              .font(.caption)
              .foregroundColor(.secondary)

            Text(barcode.value)
              .font(.system(.body, design: .monospaced))

            Text(barcode.type.rawValue)
              .font(.caption)
              .foregroundColor(.secondary)
          }
          .padding()
          .background(Color.gray.opacity(0.1))
          .cornerRadius(10)
        }
      }
      .navigationTitle("Quick Scan")
      .sheet(isPresented: $showingScanner) {
        BarcodeScannerView { scannedBarcode in
          lastScannedBarcode = scannedBarcode
          showingScanner = false
          showingAddItem = true
        }
      }
      .sheet(isPresented: $showingAddItem) {
        if let barcode = lastScannedBarcode {
          AddItemFromBarcodeView(barcode: barcode)
        }
      }
    }
  }
}

struct AddItemFromBarcodeView: View {
  @Environment(\.modelContext) private var modelContext
  @Environment(\.dismiss) private var dismiss
  @StateObject private var viewModel = ProductLookupViewModel()

  let barcode: BarcodeData
  @State private var name = ""
  @State private var quantity = 1
  @State private var category = "Uncategorized"
  @State private var hasExpirationDate = false
  @State private var expirationDate = Date()
  @State private var notes = ""
  @State private var imageURL: String?

  var body: some View {
    NavigationStack {
      ZStack {
        Form {
          Section("Scanned Barcode") {
            HStack {
              Image(systemName: "barcode")
              Text(barcode.value)
                .font(.system(.body, design: .monospaced))
            }

            HStack {
              Text("Type:")
              Spacer()
              Text(barcode.type.rawValue)
                .foregroundColor(.secondary)
            }

            if let apiProduct = viewModel.apiProduct {
              HStack {
                Image(systemName: "checkmark.circle.fill")
                  .foregroundColor(.green)
                Text("Product found: \(apiProduct.source == .openFoodFacts ? "Open Food Facts" : "UPC Database")")
                  .font(.caption)
                  .foregroundColor(.green)
              }
            }
          }

          if let imageURL = imageURL, let url = URL(string: imageURL) {
            Section("Product Image") {
              AsyncImage(url: url) { image in
                image
                  .resizable()
                  .aspectRatio(contentMode: .fit)
                  .frame(maxHeight: 200)
                  .cornerRadius(10)
              } placeholder: {
                ProgressView()
                  .frame(height: 200)
              }
            }
          }

          Section("Item Details") {
            TextField("Item Name", text: $name)
              .disabled(viewModel.isLoading)

            Stepper("Quantity: \(quantity)", value: $quantity, in: 1...999)

            Picker("Category", selection: $category) {
              ForEach(Item.categories, id: \.self) { category in
                Text(category).tag(category)
              }
            }
          }

          Section("Expiration") {
            Toggle("Has Expiration Date", isOn: $hasExpirationDate)

            if hasExpirationDate {
              DatePicker("Expiration Date",
                         selection: $expirationDate,
                         displayedComponents: .date)
            }
          }

          Section("Additional Info") {
            TextField("Notes", text: $notes, axis: .vertical)
              .lineLimit(3...6)
          }

          if let apiProduct = viewModel.apiProduct, let nutrition = apiProduct.nutritionFacts {
            Section("Nutrition Facts (per 100g)") {
              if let calories = nutrition.calories {
                HStack {
                  Text("Calories")
                  Spacer()
                  Text("\(Int(calories)) kcal")
                    .foregroundColor(.secondary)
                }
              }
              if let protein = nutrition.protein {
                HStack {
                  Text("Protein")
                  Spacer()
                  Text(String(format: "%.1f g", protein))
                    .foregroundColor(.secondary)
                }
              }
              if let carbs = nutrition.carbohydrates {
                HStack {
                  Text("Carbohydrates")
                  Spacer()
                  Text(String(format: "%.1f g", carbs))
                    .foregroundColor(.secondary)
                }
              }
              if let fat = nutrition.fat {
                HStack {
                  Text("Fat")
                  Spacer()
                  Text(String(format: "%.1f g", fat))
                    .foregroundColor(.secondary)
                }
              }
            }
          }
        }
        .disabled(viewModel.isLoading)

        if viewModel.isLoading {
          Color.black.opacity(0.3)
            .ignoresSafeArea()

          VStack {
            ProgressView()
              .scaleEffect(1.5)
              .tint(.white)
            Text("Looking up product...")
              .foregroundColor(.white)
              .padding(.top)
          }
          .padding(30)
          .background(Color.black.opacity(0.8))
          .cornerRadius(15)
        }
      }
      .navigationTitle("Add Item")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
          .disabled(viewModel.isLoading)
        }

        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Save") {
            saveItem()
          }
          .disabled(name.isEmpty || viewModel.isLoading)
        }
      }
      .alert("Product Lookup", isPresented: $viewModel.showError) {
        Button("OK") { }
      } message: {
        Text(viewModel.error ?? "Unknown error")
      }
      .task {
        await viewModel.lookupProduct(barcode: barcode.value)

        if let apiProduct = viewModel.apiProduct {
          withAnimation {
            name = apiProduct.fullProductName
            category = apiProduct.toItem().category
            imageURL = apiProduct.imageURL

            if let ingredients = apiProduct.ingredients, !ingredients.isEmpty {
              notes = "Ingredients: \(ingredients)"
            }
          }
        }
      }
    }
  }

  private func saveItem() {
    let newItem = Item(
      name: name,
      barcode: barcode.value,
      quantity: quantity,
      category: category,
      expirationDate: hasExpirationDate ? expirationDate : nil,
      notes: notes.isEmpty ? nil : notes
    )

    modelContext.insert(newItem)
    dismiss()
  }
}

struct SettingsView: View {
  var body: some View {
    NavigationStack {
      List {
        Section("About") {
          HStack {
            Text("Version")
            Spacer()
            Text("1.0.0")
              .foregroundColor(.secondary)
          }

          HStack {
            Text("Developer")
            Spacer()
            Text("Michael Trojan")
              .foregroundColor(.secondary)
          }
        }

        Section("Data") {
          Button("Export Inventory") {
          }

          Button("Clear All Data", role: .destructive) {
          }
        }
      }
      .navigationTitle("Settings")
    }
  }
}

#Preview {
  ContentView()
    .modelContainer(for: Item.self, inMemory: true)
}


