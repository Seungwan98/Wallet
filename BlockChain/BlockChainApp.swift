//
//  BlockChainApp.swift
//  BlockChain
//
//  Created by 양승완 on 12/7/25.
//

import SwiftUI

@main
struct BlockChainApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WalletHomeView()
            }
        }
    }
}
