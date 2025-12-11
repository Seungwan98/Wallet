//
//  ContentView.swift
//  BlockChain
//
//  Created by 양승완 on 12/7/25.
//

import SwiftUI

struct CreateWalletView: View {

    @StateObject private var vm = TWWalletViewModel()
    @State private var showBackupSheet = false

    var body: some View {
        VStack(spacing: 30) {

            Text("🔐 새 Ethereum 지갑 만들기")
                .font(.largeTitle)
                .bold()

            Button(action: {
                vm.createWallet()
                showBackupSheet = true
            }) {
                Text("지갑 생성하기")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(12)
            }

            if !vm.address.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("새 지갑 주소:")
                        .font(.headline)

                    Text(vm.address)
                        .font(.system(size: 14, design: .monospaced))
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding()
            }

        }
        .padding()
        .sheet(isPresented: $showBackupSheet) {
            if vm.created {
                BackupMnemonicView(mnemonic: vm.mnemonic)
            }
        }
        .onAppear {
          
        }
    }
}
