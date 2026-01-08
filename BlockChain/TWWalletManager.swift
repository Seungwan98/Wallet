//
//  TWWalletManager.swift
//  BlockChain
//

import Foundation
import WalletCore

final class TWWalletManager {
  
  private let keyStore = KeychainKeyStore()
  
  // MARK: - Create wallet
  func createWallet() throws -> (mnemonic: String, address: String) {
    
    guard let wallet = HDWallet(strength: 128, passphrase: "") else {
      throw NSError()
    }
    
    let mnemonic = wallet.mnemonic
    
    let privateKey = wallet.getKeyDerivation(
      coin: .ethereum,
      derivation: .default
    ).data
    
    // Keychain 저장
    try keyStore.storePrivateKey(privateKey)
    
    // Address 생성
    let address = wallet.getAddressDerivation(
      coin: .ethereum,
      derivation: .default
    )
    
    return (mnemonic, address)
  }
  
  // MARK: - Restore wallet (from mnemonic)
  func restoreWallet(mnemonic: String) throws -> (String) {
    
    guard let wallet = HDWallet(mnemonic: mnemonic, passphrase: "") else {
      throw NSError()
    }
    
    let privateKey = wallet.getKeyDerivation(
      coin: .ethereum,
      derivation: .default
    ).data
    
    // Keychain 저장
    try keyStore.storePrivateKey(privateKey)
    
    let address = wallet.getAddressDerivation(
      coin: .ethereum,
      derivation: .default
    )
    
    return (address)
  }
  
  // MARK: - Load wallet
  func loadWallet() throws -> (privateKey: Data, address: String) {
    
    let privateKeyData = try keyStore.loadPrivateKey()
    
    // PrivateKey 객체 만들기
    guard let privateKey = PrivateKey(data: privateKeyData) else {
      throw NSError()
    }
//    
//    // PublicKey → Address 파생 (Ethereum)
//    let publicKey = privateKey.getPublicKeySecp256k1(compressed: false)
    
    let address = CoinType.ethereum.deriveAddress(privateKey: privateKey)
    
    return (privateKeyData, address)
  }

  
  func walletExists() -> Bool {
    return (try? keyStore.loadPrivateKey()) != nil
  }

  
}
