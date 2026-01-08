//
//  AnyEncodable.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//


struct AnyEncodable: Encodable {
  private let encodeFunc: (Encoder) throws -> Void
  
  init<T: Encodable>(_ value: T) {
    self.encodeFunc = value.encode
  }
  
  func encode(to encoder: Encoder) throws {
    try encodeFunc(encoder)
  }
}
