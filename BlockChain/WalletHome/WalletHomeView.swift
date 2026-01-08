//
//  WalletHomeView.swift
//  BlockChain
//
//  Created by 양승완 on 12/9/25.
//

import SwiftUI
import OSLog
struct WalletHomeView: View {
  
  @StateObject var vm = WalletHomeViewModel()
  
  var body: some View {
    ZStack {
      AppColor.background
        .ignoresSafeArea()
      
      VStack(spacing: 20) {
        TopBar()
        
        ScrollView(showsIndicators: false) {
          VStack(spacing: 24) {
            TotalBalanceCard(vm: vm)
            QuickActionRow()
            AssetList(vm: vm)
            RecentActivityList()
          }
          .padding(.horizontal)
        }
      }
    }
    .onAppear {
      vm.fetchAlls()
    }
  }
}

struct TopBar: View {
  var body: some View {
    HStack {
      Button {
        // Profile / Settings
      } label: {
        Image(systemName: "person.circle")
          .font(.title2)
      }
      
      Spacer()
      
      Text("내 지갑")
        .font(.headline)
        .foregroundColor(.white)
      
      Spacer()
      
      Button {
        // Notifications
      } label: {
        Image(systemName: "bell")
          .font(.title2)
      }
    }
    .padding()
    .foregroundColor(.white)
  }
}
struct TotalBalanceCard: View {
  
  @ObservedObject var vm: WalletHomeViewModel
  
  var body: some View {
    ZStack(alignment: .topTrailing) {
      LinearGradient(
        colors: [AppColor.primary, AppColor.primary.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
      .cornerRadius(20)
      
      VStack(alignment: .leading, spacing: 12) {
        Text("총 자산 가치")
          .font(.caption)
          .foregroundColor(.white.opacity(0.8))
        
        Text("₩ 12,450,000")
          .font(.system(size: 32, weight: .bold))
          .foregroundColor(.white)
        
        HStack {
          Text("+5.2%")
            .font(.subheadline)
            .foregroundColor(AppColor.positive)
          
          Spacer()
          
          Text("KRW")
            .font(.caption)
            .foregroundColor(.white.opacity(0.7))
        }
        
        AddressChip(address: vm.address)
      }
      .padding()
    }
    .frame(height: 160)
  }
}
struct QuickActionRow: View {
  
  let actions: [(String, String)] = [
    ("arrow.up", "보내기"),
    ("arrow.down", "받기"),
    ("arrow.left.arrow.right", "교환"),
    ("creditcard", "구매")
  ]
  
  var body: some View {
    HStack(spacing: 16) {
      ForEach(actions, id: \.1) { icon, title in
        NavigationLink {
          destinationView(for: title)
        } label: {
          actionContent(icon: icon, title: title)
        }
        .buttonStyle(.plain)
      }
    }
  }
  
  @ViewBuilder
  private func destinationView(for title: String) -> some View {
    switch title {
    case "보내기":
      TransferSendView()
    default:
      EmptyView()
    }
  }
  
  private func actionContent(icon: String, title: String) -> some View {
    VStack(spacing: 8) {
      Image(systemName: icon)
        .font(.title2)
        .foregroundColor(AppColor.primary)
      
      Text(title)
        .font(.caption)
        .foregroundColor(.white)
    }
    .frame(maxWidth: .infinity)
    .padding()
    .background(AppColor.card)
    .cornerRadius(14)
  }
}
struct AssetList: View {
  
  @ObservedObject var vm: WalletHomeViewModel
  
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Text("보유 자산")
          .font(.headline)
          .foregroundColor(.white)
        Spacer()
        //TODO: 나중에 추가되면
        //        Button("전체보기") {}
        //          .font(.caption)
        //          .foregroundColor(AppColor.primary)
        
        CooldownButton(performAction: {
          UIImpactFeedbackGenerator(style: .medium).impactOccurred()
          vm.fetchAlls()
        })
      }
      
      ForEach(vm.chainBalances) { balance in
        AssetRow(
          name: balance.chainName ,
          symbol: balance.symbol,
          amount: "",
          value: balance.displayAmount + " " + balance.chainName
        )
        
      }
    }
  }
}

struct AssetRow: View {
  
  let name: String
  let symbol: String
  let amount: String
  let value: String
  
  var body: some View {
    HStack {
      Circle()
        .fill(AppColor.primary)
        .frame(width: 36, height: 36)
      
      VStack(alignment: .leading) {
        Text(name)
          .foregroundColor(.white)
          .font(.subheadline)
        
        Text(symbol)
          .foregroundColor(.gray)
          .font(.caption)
      }
      
      Spacer()
      
      VStack(alignment: .trailing) {
        Text(value)
          .foregroundColor(.white)
        
        Text(amount)
          .foregroundColor(.gray)
          .font(.caption)
      }
    }
    .padding()
    .background(AppColor.card)
    .cornerRadius(14)
  }
}
struct RecentActivityList: View {
  
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("최근 활동")
        .font(.headline)
        .foregroundColor(.white)
      
      ActivityRow(
        title: "Send to Mike",
        subtitle: "Today 10:23",
        amount: "-0.02 ETH",
        isPositive: false
      )
      
      ActivityRow(
        title: "Receive from Coinbase",
        subtitle: "Yesterday 14:05",
        amount: "+500 USDT",
        isPositive: true
      )
    }
  }
}
struct ActivityRow: View {
  
  let title: String
  let subtitle: String
  let amount: String
  let isPositive: Bool
  
  var body: some View {
    HStack {
      Circle()
        .fill(isPositive ? AppColor.positive : AppColor.negative)
        .frame(width: 10, height: 10)
      
      VStack(alignment: .leading) {
        Text(title)
          .foregroundColor(.white)
        Text(subtitle)
          .font(.caption)
          .foregroundColor(.gray)
      }
      
      Spacer()
      
      Text(amount)
        .foregroundColor(isPositive ? AppColor.positive : AppColor.negative)
    }
    .padding()
    .background(AppColor.card)
    .cornerRadius(14)
  }
}
struct BottomTabBar: View {
  
  var body: some View {
    HStack {
      Spacer()
      tabIcon("house.fill")
      Spacer()
      tabIcon("chart.bar")
      Spacer()
      tabIcon("arrow.left.arrow.right", isCenter: true)
      Spacer()
      tabIcon("photo.on.rectangle")
      Spacer()
      tabIcon("gearshape")
      Spacer()
    }
    .padding(.vertical, 12)
    .background(AppColor.card)
  }
  
  func tabIcon(_ name: String, isCenter: Bool = false) -> some View {
    Image(systemName: name)
      .font(isCenter ? .title : .title3)
      .foregroundColor(isCenter ? AppColor.primary : .gray)
  }
}


struct AddressChip: View {
  
  let address: String
  @State private var copied = false
  
  var body: some View {
    HStack(spacing: 8) {
      Text(address)
        .lineLimit(0)
        .font(.caption)
        .foregroundColor(.white)
        .monospaced()
      
      Button {
        UIPasteboard.general.string = address
        copied = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
          copied = false
        }
      } label: {
        Image(systemName: copied ? "checkmark" : "doc.on.doc")
          .font(.caption)
          .foregroundColor(.white.opacity(0.9))
      }
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 6)
    .background(
      LinearGradient(
        colors: [
          Color(red: 0.45, green: 0.35, blue: 1.0),
          Color(red: 0.35, green: 0.25, blue: 0.9)
        ],
        startPoint: .leading,
        endPoint: .trailing
      )
    )
    .clipShape(Capsule())
    .animation(.easeInOut, value: copied)
  }
}
#Preview {
  WalletHomeView()
}
