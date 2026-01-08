//
//  Decimal.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//

import Foundation

extension Decimal {

  /// 10^exponent 계산 (정수 지수 전용)
  func power(_ exponent: Int) -> Decimal {
    var result = Decimal(1)
    for _ in 0..<exponent {
      result *= 10
    }
    return result
  }
  
}
