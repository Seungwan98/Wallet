//
//  ChainConfig.swift
//  BlockChain
//
//  Created by 양승완 on 12/19/25.
//

import Foundation

struct ChainConfig: Identifiable {
  var id = UUID()
  let name: String
  let chainId: Int
  let rpcURL: String
  let symbol: String
}
