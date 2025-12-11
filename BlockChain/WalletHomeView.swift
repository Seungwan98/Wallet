//
//  WalletHomeView.swift
//  BlockChain
//
//  Created by 양승완 on 12/9/25.
//

import SwiftUI
import OSLog
struct WalletHomeView: View {

    @StateObject private var vm = WalletHomeViewModel()

    var body: some View {
        VStack(spacing: 20) {

            Text("지갑")
                .font(.largeTitle)
                .bold()

            if vm.address.isEmpty {
                Text("지갑이 없습니다.")
                NavigationLink("지갑 만들기") {
                    CreateWalletView()
                }
            } else {
                Text("내 지갑 주소:")
                Text(vm.address)
                    .font(.system(size: 14, design: .monospaced))
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }

            Spacer()
        }
        .onAppear {
            vm.loadWallet()
        }
        .padding()
    }
}

@MainActor
final class WalletHomeViewModel: ObservableObject {

    @Published var address: String = ""

    private let manager = TWWalletManager()

    func loadWallet() {
        if let result = try? manager.loadWallet() {
            self.address = result.address
        }
       
    }
}
