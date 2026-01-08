//
//  MainTabView.swift
//  BlockChain
//
//  Created by 양승완 on 12/31/25.
//

import SwiftUI

struct MainTabView: View {
  
  var body: some View {
    TabView {
      NavigationStack {
        WalletHomeView()
      }
      .tabItem {
        Label("홈", systemImage: "house.fill")
      }
      
      NavigationStack {
        MarketChartView()
      }
      .tabItem {
        Label("차트", systemImage: "chart.bar")
      }
      
      NavigationStack {
        EmptyView()
      }
      .tabItem {
        Label("교환", systemImage: "arrow.left.arrow.right")
      }
      
      NavigationStack {
        EmptyView()
      }
      .tabItem {
        Label("갤러리", systemImage: "photo.on.rectangle")
      }
      
      NavigationStack {
        EmptyView()
      }
      .tabItem {
        Label("설정", systemImage: "gearshape")
      }
    }
    .tint(AppColor.primary)
  }
}

#Preview {
  MainTabView()
}
