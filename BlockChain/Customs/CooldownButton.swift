//
//  CooldownButton.swift
//  BlockChain
//
//  Created by 양승완 on 12/20/25.
//

import SwiftUI

struct CooldownButton: View {
  
  @State private var isDisabled = false
  var performAction: () -> Void
  
  var body: some View {
    Button {
      guard !isDisabled else { return }
      
      isDisabled = true
      performAction()
      
      Task {
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2초
        isDisabled = false
      }
      
    } label: {
      Image(systemName: "arrow.triangle.2.circlepath")
    }
    .disabled(isDisabled)
  }
}
