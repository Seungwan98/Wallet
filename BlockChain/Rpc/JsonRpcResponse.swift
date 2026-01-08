//
//  JsonRpcResponse.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//



struct JsonRpcResponse<Result: Decodable>: Decodable {
  let result: Result?
  let error: RpcError?
}
