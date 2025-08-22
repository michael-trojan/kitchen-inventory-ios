//
//  BarcodeData.swift
//  KitchenInventory
//
//  Created by Michael Trojan on 8/22/25.
//


import Foundation

struct BarcodeData {
  let value: String
  let type: BarcodeType

  enum BarcodeType: String, CaseIterable {
    case ean13 = "EAN-13"
    case ean8 = "EAN-8"
    case upca = "UPC-A"
    case upce = "UPC-E"
    case code128 = "Code 128"
    case code39 = "Code 39"
    case qr = "QR Code"
    case dataMatrix = "Data Matrix"
    case pdf417 = "PDF417"
    case aztec = "Aztec"

    var symbologyIdentifier: String {
      switch self {
        case .ean13: return "org.iso.EAN-13"
        case .ean8: return "org.iso.EAN-8"
        case .upca: return "org.iso.UPC-A"
        case .upce: return "org.iso.UPC-E"
        case .code128: return "org.iso.Code128"
        case .code39: return "org.iso.Code39"
        case .qr: return "org.iso.QRCode"
        case .dataMatrix: return "org.iso.DataMatrix"
        case .pdf417: return "org.iso.PDF417"
        case .aztec: return "org.iso.Aztec"
      }
    }
  }
}

