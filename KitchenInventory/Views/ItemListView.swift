//
//  ItemListView.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//

import SwiftUI
import SwiftData

struct ItemListView: View {
  @Environment(\.modelContext) private var modelContext
  @Query private var items: [Item]
  @State private var searchText = ""
  @State private var selectedCategory = "All"
  @State private var showingAddItem = false

  var filteredItems: [Item] {
    items.filter { item in
      let matchesSearch = searchText.isEmpty || item.name.localizedCaseInsensitiveContains(searchText)
      let matchesCategory = selectedCategory == "All" || item.category == selectedCategory
      return matchesSearch && matchesCategory
    }
  }

  var body: some View {
    NavigationStack {
      List {
        if filteredItems.isEmpty {
          ContentUnavailableView(
            "No Items",
            systemImage: "cart",
            description: Text("Add items to your inventory")
          )
        } else {
          ForEach(filteredItems, id: \.id) { item in
            ItemRowView(item: item)
          }
          .onDelete(perform: deleteItems)
        }
      }
      .navigationTitle("Inventory")
      .searchable(text: $searchText, prompt: "Search items")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button(action: { showingAddItem = true }) {
            Label("Add Item", systemImage: "plus")
          }
        }

        ToolbarItem(placement: .navigationBarLeading) {
          Menu {
            Picker("Category", selection: $selectedCategory) {
              Text("All").tag("All")
              Divider()
              ForEach(Item.categories, id: \.self) { category in
                Text(category).tag(category)
              }
            }
          } label: {
            Label("Filter", systemImage: "line.horizontal.3.decrease.circle")
          }
        }
      }
      .sheet(isPresented: $showingAddItem) {
        AddItemView()
      }
    }
  }

  private func deleteItems(offsets: IndexSet) {
    withAnimation {
      for index in offsets {
        modelContext.delete(filteredItems[index])
      }
    }
  }
}

struct ItemRowView: View {
  let item: Item

  var body: some View {
    HStack {
      VStack(alignment: .leading, spacing: 4) {
        Text(item.name)
          .font(.headline)

        HStack {
          Label(item.category, systemImage: "folder")
            .font(.caption)
            .foregroundColor(.secondary)

          if let barcode = item.barcode {
            Label(barcode, systemImage: "barcode")
              .font(.caption)
              .foregroundColor(.secondary)
          }
        }

        if item.isExpired {
          Label("Expired", systemImage: "exclamationmark.triangle.fill")
            .font(.caption)
            .foregroundColor(.red)
        } else if item.isExpiringSoon {
          Label("Expiring Soon", systemImage: "exclamationmark.triangle")
            .font(.caption)
            .foregroundColor(.orange)
        }
      }

      Spacer()

      VStack(alignment: .trailing) {
        Text("Qty: \(item.quantity)")
          .font(.subheadline)
          .foregroundColor(.secondary)

        if let expirationDate = item.expirationDate {
          Text(expirationDate, style: .date)
            .font(.caption)
            .foregroundColor(.secondary)
        }
      }
    }
    .padding(.vertical, 4)
  }
}

#Preview {
  ItemListView()
    .modelContainer(for: Item.self, inMemory: true)
}

