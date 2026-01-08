//
//  RpcError.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//


struct RpcError: Decodable {
  let code: Int
  let message: String
}
