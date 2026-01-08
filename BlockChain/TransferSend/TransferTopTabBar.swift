//
//  TransferTopTabBar.swift
//  BlockChain
//
//  Created by 양승완 on 12/16/25.
//

import SwiftUI

struct TransferTopTabBar: View {
  
  @Environment(\.dismiss) private var dismiss
  @Binding var selectedTab: TransferTab
  @Namespace private var animation
  
  var body: some View {
    VStack(spacing: 12) {
      
      // 제목
      HStack {
        Button {
          dismiss()
        } label: {
          Image(systemName: "chevron.left")
        }
        Spacer()
        Text("Transfer")
          .font(.headline)
        Spacer()
        Image(systemName: "ellipsis")
      }
      .padding(.horizontal)
      
      // SEND / RECEIVE
      HStack {
        tabButton(title: "SEND", tab: .send)
        tabButton(title: "RECEIVE", tab: .receive)
      }
      .padding(.horizontal, 40)
      
      // Indicator
      ZStack {
          Capsule()
              .fill(Color.gray.opacity(0.3))
              .frame(height: 2)

          GeometryReader { geo in
              HStack(spacing: 0) {
                  if selectedTab == .send {
                      indicator(width: geo.size.width / 2)
                      Spacer(minLength: 0)
                  } else {
                      Spacer(minLength: 0)
                      indicator(width: geo.size.width / 2)
                  }
              }
          }
      }
      .frame(height: 2)
      .padding(.horizontal)
    }
    .padding(.top)
  }
  
  private func indicator(width: CGFloat) -> some View {
    Capsule()
      .fill(Color.blue)
      .frame(width: width, height: 2)
      .matchedGeometryEffect(id: "tab", in: animation)
  }

  
  private func tabButton(title: String, tab: TransferTab) -> some View {
    Button {
      withAnimation(.easeInOut) {
        selectedTab = tab
      }
    } label: {
      Text(title)
        .fontWeight(.semibold)
        .foregroundColor(
          selectedTab == tab ? .blue : .gray
        )
        .frame(maxWidth: .infinity)
    }
  }
}

enum TransferTab {
  case send
  case receive
}
