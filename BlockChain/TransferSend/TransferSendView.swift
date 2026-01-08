//
//  TransferSendView.swift
//  BlockChain
//
//  Created by 양승완 on 12/13/25.
//


import SwiftUI
import OSLog
import SwiftUI
struct TransferSendView: View {
  
  @StateObject var vm = TransferSendViewModel()
  
  @State private var isDropdownOpen: Bool = false
  @State private var selectedTab: TransferTab = .send

  
  var body: some View {
    VStack(spacing: 20) {
      
      // MARK: - Header
      TransferTopTabBar(selectedTab: $selectedTab)
      
      switch selectedTab {
      case .send:
        sendContent
      case .receive:
        receiveContent
      }
    }
    .background(Color.black.ignoresSafeArea())
    .foregroundColor(.white)
    .navigationBarBackButtonHidden(true)
    .toolbar(.hidden, for: .navigationBar)
  }
}
private extension TransferSendView {
  
  var sendContent: some View {
    VStack(spacing: 20) {
      ScrollView {
        VStack(spacing: 24) {
          
          // MARK: - Amount
          amountView
          
          // MARK: - Asset Picker
          assetView
          
          // MARK: - To Address
          toAddressView
          
          // MARK: - Recent
          recentView
          
          // MARK: - Network Fee
          networkFeeView
        }
        .padding(.horizontal, 20)
      }
      
      // MARK: - Preview Button
      previewButton
    }
  }
  
  var receiveContent: some View {
    EmptyView()
  }
}
private extension TransferSendView {
  
  var headerView: some View {
    VStack(spacing: 12) {
      HStack {
        Image(systemName: "chevron.left")
        Spacer()
        Text("Transfer")
          .font(.headline)
        Spacer()
        Image(systemName: "ellipsis")
      }
      .padding()
      
      HStack {
        Spacer()
        Text("SEND")
          .fontWeight(.semibold)
          .foregroundColor(.blue)
        
        Spacer()
        
        Text("RECEIVE")
          .foregroundColor(.gray)
        
        Spacer()
        
      }
      .padding(.horizontal)
      
      Rectangle()
        .frame(height: 2)
        .foregroundColor(.blue)
        .padding(.horizontal)
    }
    .padding(.top)
  }
}

private extension TransferSendView {
  
  var amountView: some View {
    VStack(spacing: 8) {
      TextField("0.0", text: $vm.amount)
        .font(.system(size: 48, weight: .bold))
        .keyboardType(.decimalPad)
        .multilineTextAlignment(.center)
      
      Text("≈ $4,230.50 USD")
        .foregroundColor(.gray)
    }
    .padding(.top, 20)
  }
}

private extension TransferSendView {
  
  var assetView: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("Asset")
        .font(.caption)
        .foregroundColor(.gray)
      
      DropDownMenu(
        options: vm.tokens,
        selectedOptionIndex: $vm.selectedIndex,
        showDropdown: $isDropdownOpen
      )
      .background(Color(.darkGray))
      .cornerRadius(14)
    }
  }
}

private extension TransferSendView {
  
  var toAddressView: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("To")
        .font(.caption)
        .foregroundColor(.gray)
      
      HStack {
        TextField("Paste address", text: $vm.toAddress)
        
        Spacer()
        
//        Image(systemName: "qrcode.viewfinder")
//        Image(systemName: "book")
      }
      .frame(height: 50)
      .padding(.horizontal)
      .background(Color(.darkGray))
      .cornerRadius(14)
    }
  }
}

private extension TransferSendView {
  
  var recentView: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("Recent")
        .font(.caption)
        .foregroundColor(.gray)

      HStack(spacing: 16) {
        recentItem(name: "Alex M.")
        recentItem(name: "Mom")
        recentItem(name: "0x4a...92")
      }
    }
    
  }
  
  func recentItem(name: String) -> some View {
    VStack {
      Circle()
        .fill(Color.gray)
        .frame(width: 44, height: 44)
      
      Text(name)
        .font(.caption2)
    }
  }
}

private extension TransferSendView {
  
  var networkFeeView: some View {
    HStack {
      VStack(alignment: .leading, spacing: 6) {
        Text("Network Fee")
          .foregroundColor(.gray)
        
        Text("Arrives in ~30 seconds")
          .font(.caption)
          .foregroundColor(.gray)
      }
      
      Spacer()
      
      HStack(spacing: 4) {
        Image(systemName: "bolt.fill")
          .foregroundColor(.green)
        
        Text("$1.20")
          .fontWeight(.semibold)
      }
    }
    .padding()
    .background(Color(.darkGray))
    .cornerRadius(14)
  }
}

private extension TransferSendView {
  
  var previewButton: some View {
    Button(action: {
      vm.sendETH()
    }) {
      HStack {
        Spacer()
        Text("Preview Send")
          .fontWeight(.semibold)
        Image(systemName: "arrow.right")
        Spacer()
      }
      .padding()
      .background(Color.blue)
      .cornerRadius(16)
      .padding(.horizontal, 20)
      .padding(.bottom, 20)
    }
  }
}


#Preview {
  TransferSendView()
}
