//
//  Data+.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//
import Foundation
extension Data {

  /// hex string ("0a12ff" or "0x0a12ff") → Data
  init(hex: String) {
    let cleanHex = hex.hasPrefix("0x")
      ? String(hex.dropFirst(2))
      : hex

    var data = Data()
    var index = cleanHex.startIndex

    while index < cleanHex.endIndex {
      let nextIndex = cleanHex.index(index, offsetBy: 2)
      let byteString = cleanHex[index..<nextIndex]
      let byte = UInt8(byteString, radix: 16) ?? 0
      data.append(byte)
      index = nextIndex
    }

    self = data
  }
}
