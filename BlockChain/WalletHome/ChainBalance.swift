//
//  ChainBalance.swift
//  BlockChain
//
//  Created by 양승완 on 12/19/25.
//

import Foundation

struct ChainBalance: Identifiable {
    let id = UUID()
    let chainName: String
    let symbol: String
    let rawHex: String
    let displayAmount: String
}
