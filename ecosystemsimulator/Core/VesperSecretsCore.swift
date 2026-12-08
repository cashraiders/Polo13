import Foundation
import CryptoKit

public struct VesperTrustPins {
    private static let lock = NSLock()
    private static var remoteToken: String?
    private static var remoteUserTrust: String?

    static var token: String {
        lock.lock()
        defer { lock.unlock() }
        if let remoteToken { return remoteToken }
        return VesperGlyphLane.joinBits([
            VesperShardAlpha.tokenBitsHead,
            VesperShardGamma.tokenBitsTail
        ])
    }

    public static var userTrust: String {
        lock.lock()
        defer { lock.unlock() }
        if let remoteUserTrust { return remoteUserTrust }
        return VesperGlyphLane.joinBytes([
            VesperShardAlpha.trustHead,
            VesperShardBeta.trustMid,
            VesperShardGamma.trustTail
        ])
    }

    static func vesperApplyRemotePins(token: String, userTrust: String) {
        lock.lock()
        defer { lock.unlock() }
        remoteToken = token
        remoteUserTrust = userTrust
    }
}

struct VesperCipherBox {

    static func vesperDeriveSymmetricKey(passphrase: String) -> SymmetricKey {
        let passwordData = Data(passphrase.utf8)
        let hashed = SHA256.hash(data: passwordData)
        return SymmetricKey(data: hashed)
    }

    static func vesperSealPlaintextStringToBase64(_ text: String, key: SymmetricKey) throws -> String {
        let data = Data(text.utf8)
        let sealedBox = try AES.GCM.seal(data, using: key)
        return sealedBox.combined!.base64EncodedString()
    }

    static func vesperOpenPlaintextStringFromBase64(_ text: String, key: SymmetricKey) throws -> String {
        guard let combined = Data(base64Encoded: text) else {
            throw VesperCipherFault.invalidBase64Payload
        }

        let sealedBox = try AES.GCM.SealedBox(combined: combined)
        let plaintext = try AES.GCM.open(sealedBox, using: key)

        guard let plainString = String(data: plaintext, encoding: .utf8) else {
            throw VesperCipherFault.invalidUTF8Plaintext
        }

        return plainString
    }
}

enum VesperCipherFault: Error {
    case invalidBase64Payload
    case invalidUTF8Plaintext
}

struct VesperLockedPayload {
    private static let lock = NSLock()
    private static var remoteEncryptedEndpoint: String?

    static var encryptedEndpoint: String {
        lock.lock()
        defer { lock.unlock() }
        if let remoteEncryptedEndpoint { return remoteEncryptedEndpoint }
        return VesperGlyphLane.joinBytes([
            VesperShardBeta.sealChunkA,
            VesperShardDelta.sealChunkB,
            VesperShardEpsilon.sealChunkC,
            VesperShardZeta.sealChunkD
        ])
    }

    static func vesperApplyRemoteEndpoint(_ encryptedEndpoint: String) {
        lock.lock()
        defer { lock.unlock() }
        remoteEncryptedEndpoint = encryptedEndpoint
    }
}

struct VesperDerivedKeyRing {
    static var derivedKey: SymmetricKey {
        VesperCipherBox.vesperDeriveSymmetricKey(passphrase: VesperTrustPins.token)
    }
}
