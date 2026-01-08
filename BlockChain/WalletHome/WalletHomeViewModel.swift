//
//  WalletHomeViewModel.swift
//  BlockChain
//
//  Created by 양승완 on 12/12/25.
//
import SwiftUI
import BigInt
let rpcURL = "https://eth-sepolia.g.alchemy.com/v2/Vvc6WOPo5ACyx0XGk1uQX"
let sepoliaTokenAddress = "0x779877A7B0D9E8603169DdbD7836e478b4624789"
let infuraProjectId = "604328a58ad8423b9b68aed20f554eea"

@MainActor
class WalletHomeViewModel: ObservableObject {

  @Published var chainBalances: [ChainBalance] = []
  
  let ethereumChains: [ChainConfig] = ChainConfig.walletChains
  @Published var address: String = ""
  @Published var ethBalance: String = ""
  @Published var tokenBalance: String = ""
  
  private let manager = TWWalletManager()
  private var ethereumRPC: EthereumRPC?
  
  func fetchAlls() {
    Task {
      loadWallet()
      let results = await self.fetchAllBalances(address: address, chains: ethereumChains)
      makeChainBalances(rawBalances: results)

      print("onAppear ::: chains :: \(results)")

    }
  }
  
  func loadWallet() {
    if let result = try? manager.loadWallet() {
      print("addres: \(result)")
      self.address = result.address
    }
  }
  
  func getETHGetBalance() {
    ethereumRPC = EthereumRPC(rpcURL: rpcURL)
    Task {
      do {
        let hexBalance = try await ethereumRPC?.getBalance(address: address)
        
        let hexString = String(hexBalance?.dropFirst(2) ?? "")
        let balanceWei = UInt64(hexString, radix: 16) ?? 0
        let balanceEth = Double(balanceWei) / pow(10, 18)
        
        print("ETH 잔고: ", balanceEth)
        ethBalance = "ETH 잔고: \(balanceEth)"
      } catch {
        ethBalance = "잔고 조회 실패"
        print("잔고 조회 실패:", error)
      }
    }
  }
  
  func getToken() {
      ethereumRPC = EthereumRPC(rpcURL: rpcURL)

      Task {
          do {
              guard let rpc = ethereumRPC else { return }

              // 1️⃣ raw balance (hex)
              let hexBalance = try await rpc.getERC20Balance(
                  tokenContract: sepoliaTokenAddress,
                  walletAddress: address
              )

              // 2️⃣ decimals 조회
              let decimals = try await rpc.getERC20Decimals(
                  tokenContract: sepoliaTokenAddress
              )

              // 3️⃣ hex → 사람이 보는 값
              let displayBalance = decodeERC20Balance(
                  rawHex: hexBalance,
                  decimals: decimals
              )

              // 4️⃣ UI용 포맷
              let formatted = formatTokenAmount(
                  displayBalance,
                  maxFractionDigits: 4
              )

              self.tokenBalance = "Token 잔고: \(formatted)"

          } catch {
              self.tokenBalance = "잔고 조회 실패"
              print("Token 조회 실패:", error)
          }
      }
  }
  func fetchAllBalances(
      address: String,
      chains: [ChainConfig]
  ) async -> [String: String] {

      await withTaskGroup(of: (String, String?).self) { group in
          for chain in chains {
              group.addTask {
                  let rpc = EthereumRPC(rpcURL: chain.rpcURL)
                  let balance = try? await rpc.getBalance(address: address)
                  return (chain.name, balance)
              }
          }

          var result: [String: String] = [:]
          for await (name, balance) in group {
              result[name] = balance ?? "0x0"
          }
          return result
      }
  }
  
  func makeChainBalances(
      rawBalances: [String: String]
  ) {
      self.chainBalances = ethereumChains.map { chain in
          let rawHex = rawBalances[chain.name] ?? "0x0"

          let display = weiHexToETHString(rawHex)

          return ChainBalance(
              chainName: chain.name,
              symbol: chain.symbol,
              rawHex: rawHex,
              displayAmount: display
          )
      }
  }


}

extension WalletHomeViewModel {
  
  func weiHexToETHString(_ hex: String) -> String {
      let cleanHex = hex.hasPrefix("0x") ? String(hex.dropFirst(2)) : hex
      let wei = BigUInt(cleanHex, radix: 16) ?? 0

      let ethDecimal = Decimal(string: wei.description)! / pow10(18)

      return formatTokenAmount(
          ethDecimal,
          maxFractionDigits: 6
      )
  }
  
  func decodeERC20Balance(
      rawHex: String,
      decimals: Int
  ) -> Decimal {

      // 1. "0x" 제거
      let hex = rawHex.hasPrefix("0x")
          ? String(rawHex.dropFirst(2))
          : rawHex

      // 2. hex → BigUInt (uint256)
      let raw = BigUInt(hex, radix: 16) ?? 0

      // 3. 10^decimals 계산
      let divisor = pow10(decimals)

      // 4. 사람이 보는 값으로 변환
      let decimalRaw = Decimal(string: raw.description) ?? 0
      return decimalRaw / divisor
  }
  
  func formatTokenAmount(
      _ amount: Decimal,
      maxFractionDigits: Int = 6
  ) -> String {

      let formatter = NumberFormatter()
      formatter.numberStyle = .decimal
      formatter.maximumFractionDigits = maxFractionDigits
      formatter.minimumFractionDigits = 0

      return formatter.string(from: amount as NSDecimalNumber) ?? "0"
  }
  
  func pow10(_ n: Int) -> Decimal {
      var result = Decimal(1)
      for _ in 0..<n {
          result *= 10
      }
      return result
  }
}
