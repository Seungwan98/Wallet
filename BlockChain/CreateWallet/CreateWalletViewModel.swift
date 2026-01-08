//
//  MainV<.swift
//  BlockChain
//
//  Created by 양승완 on 12/7/25.
//
import SwiftUI
import WalletCore

@MainActor
final class CreateWalletViewModel: ObservableObject {
  @Published var address: String = ""
  @Published var mnemonic: String = ""
  @Published var created = false
  
  private let manager = TWWalletManager()
  
  func createWallet() {
    do {
      let result = try manager.createWallet()
      self.mnemonic = result.mnemonic
      self.address = result.address
      self.created = true  // 지갑 생성 완료 상태
    } catch {
      print("\(error) ::: error")
    }

  }
  

}
