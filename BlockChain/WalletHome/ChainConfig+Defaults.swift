//
//  ChainConfig+Defaults.swift
//  BlockChain
//
//  Created by 양승완 on 1/7/26.
//

import Foundation

extension ChainConfig {
  static let walletChains: [ChainConfig] = [
    ChainConfig(
      name: "Ethereum",
      chainId: 1,
      rpcURL: "https://mainnet.infura.io/v3/\(infuraProjectId)",
      symbol: "ETH"
    ),
    ChainConfig(
      name: "Sepolia",
      chainId: 11155111,
      rpcURL: "https://sepolia.infura.io/v3/\(infuraProjectId)",
      symbol: "ETH"
    ),
    ChainConfig(
      name: "Arbitrum",
      chainId: 42161,
      rpcURL: "https://arb1.arbitrum.io/rpc",
      symbol: "ETH"
    ),
    ChainConfig(
      name: "Optimism",
      chainId: 10,
      rpcURL: "https://mainnet.optimism.io",
      symbol: "ETH"
    ),
    ChainConfig(
      name: "Base",
      chainId: 8453,
      rpcURL: "https://mainnet.base.org",
      symbol: "ETH"
    ),
    ChainConfig(
      name: "Polygon",
      chainId: 137,
      rpcURL: "https://polygon-rpc.com",
      symbol: "MATIC"
    )
  ]

  static let transferChains: [ChainConfig] = [
    ChainConfig(
      name: "Ethereum",
      chainId: 11155111,
      rpcURL: rpcURL,
      symbol: "ETH"
    ),
    ChainConfig(
      name: "Polygon",
      chainId: 137,
      rpcURL: "https://polygon-rpc.com",
      symbol: "MATIC"
    )
  ]
}
