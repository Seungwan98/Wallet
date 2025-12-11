//
//  BackupMnemonicView.swift
//  BlockChain
//
//  Created by 양승완 on 12/9/25.
//


import SwiftUI

struct BackupMnemonicView: View {

    let mnemonic: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 25) {

            Text("📝 니모닉 백업")
                .font(.title)
                .bold()

            Text("12단어를 정확하게 적어두세요. 이 단어들은 지갑을 복구하는 유일한 방법입니다.")
                .font(.subheadline)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)

            // 니모닉 12단어 표시
            let words = mnemonic.split(separator: " ")

            LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 3), spacing: 16) {
                ForEach(words.indices, id: \.self) { i in
                    Text("\(i+1). \(words[i])")
                        .font(.system(size: 14, design: .monospaced))
                        .padding(8)
                        .frame(maxWidth: .infinity)
                        .background(Color.orange.opacity(0.2))
                        .cornerRadius(8)
                }
            }
            .padding()

            Button(action: {
                dismiss()
            }) {
                Text("백업 완료")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.3))
                    .cornerRadius(12)
            }

            Spacer()
        }
        .padding()
    }
}
