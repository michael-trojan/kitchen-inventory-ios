//
//  AddItemView.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//

import SwiftUI
import SwiftData

struct AddItemView: View {
  @Environment(\.modelContext) private var modelContext
  @Environment(\.dismiss) private var dismiss

  @State private var name = ""
  @State private var barcode = ""
  @State private var quantity = 1
  @State private var category = "Uncategorized"
  @State private var hasExpirationDate = false
  @State private var expirationDate = Date()
  @State private var notes = ""
  @State private var showingScanner = false

  var body: some View {
    NavigationStack {
      Form {
        Section("Item Details") {
          TextField("Item Name", text: $name)

          HStack {
            TextField("Barcode", text: $barcode)
            Button(action: { showingScanner = true }) {
              Image(systemName: "barcode.viewfinder")
                .foregroundColor(.accentColor)
            }
          }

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
      }
      .navigationTitle("Add Item")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
        }

        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Save") {
            saveItem()
          }
          .disabled(name.isEmpty)
        }
      }
      .sheet(isPresented: $showingScanner) {
        BarcodeScannerView { scannedBarcode in
          self.barcode = scannedBarcode.value
          showingScanner = false
        }
      }
    }
  }

  private func saveItem() {
    let newItem = Item(
      name: name,
      barcode: barcode.isEmpty ? nil : barcode,
      quantity: quantity,
      category: category,
      expirationDate: hasExpirationDate ? expirationDate : nil,
      notes: notes.isEmpty ? nil : notes
    )

    modelContext.insert(newItem)
    dismiss()
  }
}

#Preview {
  AddItemView()
    .modelContainer(for: Item.self, inMemory: true)
}

