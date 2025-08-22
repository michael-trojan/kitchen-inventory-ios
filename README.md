# Kitchen Inventory iOS

A SwiftUI-based iOS application for managing kitchen inventory using barcode scanning and product lookup APIs.

## Features

- **Barcode Scanning**: Use your device's camera to scan product barcodes
- **Multi-Provider Product Lookup**: Automatically fetches product information from multiple sources
  - OpenFoodFacts (primary provider)
  - UPC Database (fallback provider)
- **Manual Entry**: Add items manually when barcode scanning isn't available
- **Inventory Management**: Track quantities and manage your kitchen inventory
- **Persistent Storage**: Items are saved locally on your device using UserDefaults

## Requirements

- iOS 14.0+
- Xcode 13.0+
- Swift 5.5+

## Installation

1. Clone the repository:
```bash
git clone https://github.com/michael-trojan/kitchen-inventory-ios.git
cd kitchen-inventory-ios
```

2. Open the project in Xcode:
```bash
open KitchenInventory.xcodeproj
```

3. Build and run the project on your simulator or device

## Project Structure

```
KitchenInventory/
├── Models/
│   ├── Item.swift                    # Core item model with persistence
│   ├── BarcodeData.swift             # Barcode scanning data model
│   ├── APIProduct.swift              # Unified product API model
│   ├── OpenFoodFactsResponse.swift   # OpenFoodFacts API response model
│   └── UPCDatabaseResponse.swift     # UPC Database API response model
├── Views/
│   ├── ContentView.swift             # Main tab navigation
│   ├── ItemListView.swift            # Inventory list display
│   ├── AddItemView.swift             # Add new items interface
│   └── BarcodeScannerView.swift      # Camera barcode scanner
├── ViewModels/
│   └── ProductLookupViewModel.swift  # Product lookup logic
├── Services/
│   ├── BarcodeAPIService.swift       # Main API service coordinator
│   ├── ProductAPIProvider.swift      # Protocol for API providers
│   ├── OpenFoodFactsProvider.swift   # OpenFoodFacts API implementation
│   └── UPCDatabaseProvider.swift     # UPC Database API implementation
└── KitchenInventoryApp.swift         # App entry point
```

## Architecture

### Design Patterns
- **MVVM Architecture**: Separation of concerns with ViewModels handling business logic
- **Protocol-Oriented Programming**: API providers conform to `ProductAPIProvider` protocol
- **Async/Await**: Modern Swift concurrency for API calls

### Key Components

#### Models
- `Item`: Core data model representing inventory items with Codable support for persistence
- `BarcodeData`: Encapsulates barcode scanning results
- `APIProduct`: Unified product model that different API responses map to

#### Services
- **BarcodeAPIService**: Orchestrates multiple API providers with automatic fallback
- **ProductAPIProvider Protocol**: Defines interface for product lookup providers
- **API Providers**: Concrete implementations for OpenFoodFacts and UPC Database

#### Views
- **ContentView**: Tab-based navigation between inventory and add item screens
- **ItemListView**: Displays inventory with swipe-to-delete functionality
- **AddItemView**: Combines barcode scanning with manual entry options
- **BarcodeScannerView**: AVFoundation-based camera barcode scanner

## API Integration

### OpenFoodFacts
- Primary provider for product information
- Free and open database
- No API key required
- Endpoint: `https://world.openfoodfacts.org/api/v0/product/{barcode}.json`

### UPC Database
- Fallback provider when OpenFoodFacts doesn't have the product
- Requires API key (currently using trial key)
- Endpoint: `https://api.upcdatabase.org/product/{barcode}`

## Usage

1. **Adding Items**:
   - Tap the "Add Item" tab
   - Either scan a barcode or enter product details manually
   - Adjust quantity as needed
   - Tap "Add Item" to save

2. **Viewing Inventory**:
   - The "Inventory" tab shows all saved items
   - Items display name, brand, and quantity

3. **Removing Items**:
   - Swipe left on any item in the inventory list
   - Tap "Delete" to remove

## Permissions

The app requires the following permissions:
- **Camera**: For barcode scanning functionality

## Future Enhancements

- [ ] CloudKit sync for multi-device support
- [ ] Expiration date tracking
- [ ] Shopping list generation
- [ ] Recipe suggestions based on inventory
- [ ] Nutritional information display
- [ ] Categories and filtering
- [ ] Barcode generation for custom items
- [ ] Export/Import functionality

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is available under the MIT License. See the LICENSE file for more info.

## Author

Michael Trojan

## Acknowledgments

- [OpenFoodFacts](https://world.openfoodfacts.org/) for providing free product data
- [UPC Database](https://upcdatabase.org/) for additional product information