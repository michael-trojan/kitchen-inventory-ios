//
//  BarcodeScannerView.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//

import SwiftUI
import VisionKit
import Vision

struct BarcodeScannerView: View {
  @Environment(\.dismiss) private var dismiss
  @State private var isScanning = true
  @State private var showingAlert = false
  @State private var alertMessage = ""

  let onScan: (BarcodeData) -> Void

  var body: some View {
    NavigationStack {
      ZStack {
        if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
          DataScannerViewRepresentable(
            recognizedDataTypes: [.barcode()],
            isScanning: $isScanning,
            onScan: handleScan
          )
          .ignoresSafeArea()

          VStack {
            Spacer()

            ScannerOverlayView()
              .padding()

            Spacer()

            HStack {
              Button("Cancel") {
                dismiss()
              }
              .padding()
              .background(Color.black.opacity(0.7))
              .foregroundColor(.white)
              .cornerRadius(10)

              Spacer()

              Button(action: toggleScanning) {
                Image(systemName: isScanning ? "pause.circle.fill" : "play.circle.fill")
                  .font(.largeTitle)
                  .foregroundColor(.white)
              }
              .padding()
            }
            .padding()
          }
        } else {
          ContentUnavailableView(
            "Scanner Unavailable",
            systemImage: "barcode.viewfinder",
            description: Text("Barcode scanning is not available on this device")
          )
        }
      }
      .navigationTitle("Scan Barcode")
      .navigationBarTitleDisplayMode(.inline)
      .navigationBarHidden(true)
      .alert("Scanning Error", isPresented: $showingAlert) {
        Button("OK") { }
      } message: {
        Text(alertMessage)
      }
    }
  }

  private func handleScan(item: RecognizedItem) {
    switch item {
      case .barcode(let barcode):
        if let value = barcode.payloadStringValue {
          let barcodeType = mapSymbologyToBarcodeType(barcode.observation.symbology)
          let barcodeData = BarcodeData(value: value, type: barcodeType)

          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          onScan(barcodeData)
        }
      default:
        break
    }
  }

  private func toggleScanning() {
    isScanning.toggle()
  }

  private func mapSymbologyToBarcodeType(_ symbology: VNBarcodeSymbology) -> BarcodeData.BarcodeType {
    switch symbology {
      case .ean13: return .ean13
      case .ean8: return .ean8
      case .upce: return .upce
      case .code128: return .code128
      case .code39: return .code39
      case .qr: return .qr
      case .dataMatrix: return .dataMatrix
      case .pdf417: return .pdf417
      case .aztec: return .aztec
      default: return .upca
    }
  }
}

struct ScannerOverlayView: View {
  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: "barcode.viewfinder")
        .font(.system(size: 50))
        .foregroundColor(.white)

      Text("Position barcode within frame")
        .font(.headline)
        .foregroundColor(.white)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.7))
        .cornerRadius(10)
    }
  }
}

struct DataScannerViewRepresentable: UIViewControllerRepresentable {
  let recognizedDataTypes: Set<DataScannerViewController.RecognizedDataType>
  @Binding var isScanning: Bool
  let onScan: (RecognizedItem) -> Void

  func makeUIViewController(context: Context) -> DataScannerViewController {
    let scanner = DataScannerViewController(
      recognizedDataTypes: recognizedDataTypes,
      qualityLevel: .balanced,
      recognizesMultipleItems: false,
      isHighFrameRateTrackingEnabled: false,
      isPinchToZoomEnabled: true,
      isGuidanceEnabled: true,
      isHighlightingEnabled: true
    )
    scanner.delegate = context.coordinator
    return scanner
  }

  func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {
    if isScanning {
      try? uiViewController.startScanning()
    } else {
      uiViewController.stopScanning()
    }
  }

  func makeCoordinator() -> Coordinator {
    Coordinator(self)
  }

  class Coordinator: NSObject, DataScannerViewControllerDelegate {
    let parent: DataScannerViewRepresentable

    init(_ parent: DataScannerViewRepresentable) {
      self.parent = parent
    }

    func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
      guard let item = addedItems.first else { return }
      parent.onScan(item)
    }

    func dataScanner(_ dataScanner: DataScannerViewController, didRemove removedItems: [RecognizedItem], allItems: [RecognizedItem]) {
    }

    func dataScanner(_ dataScanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable) {
    }
  }
}

#Preview {
  BarcodeScannerView { barcode in
    print("Scanned: \(barcode.value)")
  }
}

