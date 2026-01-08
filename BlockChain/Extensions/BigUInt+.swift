//
//  BigUInt+.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//

import BigInt
import Foundation

extension BigUInt {
  func toUInt256Data() -> Data {
    let data = self.serialize() // big-endian
    if data.count >= 32 { return data }
    return Data(repeating: 0, count: 32 - data.count) + data
  }
}
extension BigUInt {
    func toData() -> Data {
        let serialized = self.serialize()
        return serialized.isEmpty ? Data([0]) : serialized
    }
}
