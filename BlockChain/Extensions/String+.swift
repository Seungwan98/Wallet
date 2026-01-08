//
//  String+.swift
//  BlockChain
//
//  Created by 양승완 on 12/15/25.
//

extension String {
  func leftPad(to length: Int) -> String {
    String(repeating: "0", count: max(0, length - count)) + self
  }
  
  func drop0x() -> String {
    if hasPrefix("0x") {
      return String(dropFirst(2))
    }
    return self
  }
  
  func shortAddress(head: Int = 4, tail: Int = 4) -> String {
      guard count > head + tail else { return self }

      let start = self.prefix(head)
      let end = self.suffix(tail)

      return "\(start)...\(end)"
  }
}
