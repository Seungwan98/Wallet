//
//  EthereumRPC.swift
//  BlockChain
//
//  Created by 양승완 on 12/12/25.
//
//  역할:
//  - Ethereum JSON-RPC 호출 담당
//  - ETH / ERC20 잔고 조회
//  - ERC20 토큰 전송 (raw transaction 생성 + 서명 + 브로드캐스트)
//

import Foundation
import BigInt
import WalletCore


/// Ethereum 네트워크와 직접 통신하는 RPC 레이어
final class EthereumRPC {
  
  /// RPC 엔드포인트 (Infura, Alchemy, 직접 노드 등)
  let rpcURL: String
  
  /// 개인키를 Keychain에서 로드하기 위한 스토어
  let keyStore: KeychainKeyStore
  
  /// 지갑 주소 / 키 관리 (WalletCore 기반)
  let walletManager: TWWalletManager
  
  init(rpcURL: String) {
    self.rpcURL = rpcURL
    self.keyStore = KeychainKeyStore()
    self.walletManager = TWWalletManager()
  }
  
  // MARK: - ETH Balance
  
  /// ETH 잔고 조회
  ///
  /// - Parameter address: 조회할 지갑 주소
  /// - Returns: wei 단위의 hex string ("0x...")
  ///
  /// JSON-RPC:
  /// eth_getBalance(address, "latest")
  func getBalance(address: String) async throws -> String {
    try await rpcCall(
      method: "eth_getBalance",
      params: [address, "latest"]
    )
  }
  
  // MARK: - ERC20 Balance
  
  /// ERC20 토큰 잔고 조회
  ///
  /// 내부적으로:
  /// - eth_call
  /// - balanceOf(address) 호출
  ///
  /// - Returns: 토큰의 raw balance (decimals 미적용, hex string)
  func getERC20Balance(
    tokenContract: String,
    walletAddress: String
  ) async throws -> String {
    
    let methodID = ERC20MethodID.balanceOf
    
    let paddedAddress = walletAddress
      .lowercased()
      .replacingOccurrences(of: "0x", with: "")
      .leftPad(to: 64)
    
    let data = "0x" + methodID + paddedAddress
    
    let callObject = EthCallObject(
      to: tokenContract,
      data: data
    )
    
    return try await rpcCall(
      method: "eth_call",
      params: [
        AnyEncodable(callObject),
        AnyEncodable("latest")
      ]
    )
  }
  
  // MARK: - ERC20 Token Transfer
  
  /// ERC20 토큰 전송
  ///
  /// 실제로는:
  /// - ETH 트랜잭션 생성
  /// - 컨트랙트의 transfer(to, amount) 호출
  /// - gas는 ETH로 지불
  func sendToken(
    toAddress: String,
    displayAmount: Decimal,
    tokenContractAddress: String
  ) {
    Task {
      let (_, fromAddress) = try walletManager.loadWallet()
      let privateKeyData = try keyStore.loadPrivateKey()
      
      // 1️⃣ decimals 조회
      let decimals = try await getERC20Decimals(
        tokenContract: tokenContractAddress
      )
      
      // 2️⃣ raw amount 계산
      let rawAmount = makeRawAmount(
        displayAmount: displayAmount,
        decimals: decimals
      )
      
      // 3️⃣ ERC20 payload
      var erc20 = TW_Ethereum_Proto_Transaction.ERC20Transfer()
      erc20.to = toAddress
      erc20.amount = rawAmount.serialize()
      
      var txPayload = TW_Ethereum_Proto_Transaction()
      txPayload.transactionOneof = .erc20Transfer(erc20)
      
      // 4️⃣ nonce
      let nonceHex = try await getTransactionCount(address: fromAddress)
      let nonce = BigUInt(nonceHex.drop0x(), radix: 16)!
      
      // 5️⃣ signing input
      var input = TW_Ethereum_Proto_SigningInput()
      input.chainID = BigUInt(11155111).toUInt256Data()
      input.nonce = nonce.toUInt256Data()
      input.txMode = .legacy
      input.gasPrice = BigUInt(20_000_000_000).toUInt256Data()
      input.gasLimit = BigUInt(100_000).toUInt256Data()
      input.toAddress = tokenContractAddress
      input.privateKey = privateKeyData
      input.transaction = txPayload
      
      // 6️⃣ sign + send
      let output: TW_Ethereum_Proto_SigningOutput =
      AnySigner.sign(input: input, coin: .ethereum)
      
      let txHash = try await sendRawTransaction(output.encoded.hexString)
      print("txHash:", txHash)
    }
  }
  func sendETH(
      toAddress: String,
      displayAmount: Decimal,
      chainId: Int = 11155111
  ) {
      Task {
          do {
              let (_, fromAddress) = try walletManager.loadWallet()
              let privateKey = try keyStore.loadPrivateKey()

              // 1️⃣ ETH → wei
              let wei = makeRawAmount(
                  displayAmount: displayAmount,
                  decimals: 18
              )

              // 2️⃣ nonce
              let nonceHex = try await getTransactionCount(address: fromAddress)
              let nonce = BigUInt(nonceHex.drop0x(), radix: 16) ?? 0

              // 3️⃣ ✅ Native ETH Transfer payload
              var transfer = TW_Ethereum_Proto_Transaction.Transfer()
              transfer.amount = wei.serialize()   // uint256 → Data
              transfer.data = Data()              // ETH 전송은 빈 data

              // 4️⃣ Transaction payload
              var txPayload = TW_Ethereum_Proto_Transaction()
              txPayload.transactionOneof = .transfer(transfer)

              // 5️⃣ SigningInput
              var input = TW_Ethereum_Proto_SigningInput()
              input.chainID = BigUInt(chainId).toUInt256Data()
              input.nonce   = nonce.toUInt256Data()
              input.txMode  = .legacy

              let networkGasPrice = try await getGasPrice()
              let minGasPrice = chainId == 137 ? BigUInt(25_000_000_000) : BigUInt(0)
              let gasPrice = max(networkGasPrice, minGasPrice)
              input.gasPrice = gasPrice.toUInt256Data()
              input.gasLimit = BigUInt(21_000).toUInt256Data()

              // ⭐ ETH 전송에서 받는 주소는 여기
              input.toAddress = toAddress

              input.privateKey = privateKey
              input.transaction = txPayload

              // 6️⃣ sign
              let output: TW_Ethereum_Proto_SigningOutput =
                  AnySigner.sign(input: input, coin: .ethereum)

              // 7️⃣ send
              let txHash = try await sendRawTransaction(output.encoded.hexString)
              print("ETH txHash:", txHash)

          } catch {
              print("sendETH error:", error)
          }
      }
  }}

extension EthereumRPC {
  
  /// nonce 조회 (hex string) - pending 권장
  func getTransactionCount(address: String) async throws -> String {
    try await rpcCall(
      method: "eth_getTransactionCount",
      params: [address, "pending"]
    )
  }
  
  /// 현재 네트워크 gas price (wei)
  func getGasPrice() async throws -> BigUInt {
    let hex: String = try await rpcCall(
      method: "eth_gasPrice",
      params: [String]()
    )
    
    return BigUInt(hex.drop0x(), radix: 16) ?? 0
  }
  
  /// 서명된 raw transaction 전송
  func sendRawTransaction(_ rawTx: String) async throws -> String {
    let hex = rawTx.hasPrefix("0x") ? rawTx : "0x" + rawTx
    return try await rpcCall(
      method: "eth_sendRawTransaction",
      params: [hex]
    ) as String
  }
  
  func makeRawAmount(
    displayAmount: Decimal,
    decimals: Int
  ) -> BigUInt {
    
    let multiplier = Decimal(10).power(decimals)
    let rawDecimal = displayAmount * multiplier
    
    // Decimal → String → BigUInt (정밀도 보존)
    return BigUInt(rawDecimal.description)!
  }
  
  /// ERC20 decimals 조회
  ///
  /// - Parameter tokenContract: ERC20 컨트랙트 주소
  /// - Returns: decimals 값 (Int)
  ///
  /// 내부 동작:
  /// - eth_call
  /// - decimals() 함수 호출
  func getERC20Decimals(
    tokenContract: String
  ) async throws -> Int {
    
    let data = "0x" + ERC20MethodID.decimals
    
    let callObject = EthCallObject(
      to: tokenContract,
      data: data
    )
    
    let hex: String = try await rpcCall(
      method: "eth_call",
      params: [
        AnyEncodable(callObject),
        AnyEncodable("latest")
      ]
    )
    
    return Int(BigUInt(hex.drop0x(), radix: 16) ?? 0)
  }
  
  
  func callERC20StringMethod(
    tokenContract: String,
    methodID: String
  ) async throws -> String {
    
    let callObject = EthCallObject(
      to: tokenContract,
      data: "0x" + methodID
    )
    
    let hex: String = try await rpcCall(
      method: "eth_call",
      params: [
        AnyEncodable(callObject),
        AnyEncodable("latest")
      ]
    )
    
    return decodeERC20String(hex)
  }
}

extension EthereumRPC {
  
  /// 공통 JSON-RPC 호출
  func rpcCall<Result: Decodable, Params: Encodable>(
    method: String,
    params: Params
  ) async throws -> Result {
    
    let body = JsonRpcRequest(
      method: method,
      params: params
    )
    
    var request = URLRequest(url: URL(string: rpcURL)!)
    request.httpMethod = "POST"
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(body)
    
    let (data, _) = try await URLSession.shared.data(for: request)
    
    let decoded = try JSONDecoder().decode(
      JsonRpcResponse<Result>.self,
      from: data
    )
    
    if let error = decoded.error {
      throw NSError(
        domain: "EthereumRPC",
        code: error.code,
        userInfo: [NSLocalizedDescriptionKey: error.message]
      )
    }
    
    guard let result = decoded.result else {
      throw NSError(
        domain: "EthereumRPC",
        code: -1,
        userInfo: [NSLocalizedDescriptionKey: "No result returned"]
      )
    }
    
    return result
  }
}

extension EthereumRPC {
  func decodeERC20String(_ hex: String) -> String {
    let clean = hex.replacingOccurrences(of: "0x", with: "")
    
    // bytes32 case (64 hex chars)
    if clean.count == 64 {
      let data = Data(hex: clean)
      return String(bytes: data, encoding: .utf8)?
        .trimmingCharacters(in: .controlCharacters.union(.whitespaces))
      ?? ""
    }
    
    // string case (ABI encoded)
    let data = Data(hex: clean)
    
    // ABI: offset(32) + length(32) + string bytes
    guard data.count > 64 else { return "" }
    
    let lengthData = data.subdata(in: 32..<64)
    let lengthBig = BigUInt(lengthData)   // lengthData는 32바이트
    let length = Int(lengthBig)
    
    let stringData = data.subdata(in: 64..<64 + length)
    return String(bytes: stringData, encoding: .utf8) ?? ""
  }
}
