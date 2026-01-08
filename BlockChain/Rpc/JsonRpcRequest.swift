//
//  JsonRpcRequest.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//



struct JsonRpcRequest<T: Encodable>: Encodable {
  let jsonrpc = "2.0"
  let method: String
  let params: T
  let id: Int = 1
}
