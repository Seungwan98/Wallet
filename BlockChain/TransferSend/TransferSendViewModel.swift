//
//  TransferSendViewModel.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//

import Foundation
class TransferSendViewModel: ObservableObject {
  
  private let chains: [ChainConfig] = ChainConfig.transferChains
  
  var tokens: [String] {
    chains.map(\.name)
  }
  
  @Published var address = ""
  @Published var amount: String = ""
  @Published var toAddress: String = ""
  @Published var selectedAsset: String = "Ethereum (ETH)"
  
  @Published var selectedIndex: Int = 0
  
  private var selectedChain: ChainConfig {
    guard chains.indices.contains(selectedIndex) else {
      return chains[0]
    }
    
    return chains[selectedIndex]
  }
  
  func sendToken() {
    
    let rpc = EthereumRPC(rpcURL: "https://eth-sepolia.g.alchemy.com/v2/Vvc6WOPo5ACyx0XGk1uQX")
  
    
    let amount = !amount.isEmpty ? Decimal(string: amount)! : Decimal(string: "0.0")!

    rpc.sendToken(toAddress: toAddress, displayAmount: amount, tokenContractAddress: sepoliaTokenAddress)

  }
  func sendETH() {
    
    let chain = selectedChain
    let rpc = EthereumRPC(rpcURL: chain.rpcURL)
  
    let amount = !amount.isEmpty ? Decimal(string: amount)! : Decimal(string: "0.0")!

    rpc.sendETH(
      toAddress: toAddress,
      displayAmount: amount,
      chainId: chain.chainId
    )

  }
  
  
}
