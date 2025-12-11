import Foundation
import Security

final class KeychainKeyStore {

    private let keyTag = "com.blockchainapp.eth.privatekey"

    func storePrivateKey(_ key: Data) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyTag,
            kSecValueData as String: key,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else { throw NSError() }
    }

    func loadPrivateKey() throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyTag,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let result = SecItemCopyMatching(query as CFDictionary, &item)

        guard result == errSecSuccess, let data = item as? Data else {
            throw NSError()
        }

        return data
    }
}
