import Foundation
import CryptoKit

public struct VesperTrustPins {
    static var token: String {
        VesperGlyphLane.joinBits([
            VesperShardAlpha.tokenBitsHead,
            VesperShardGamma.tokenBitsTail
        ])
    }

    public static var userTrust: String {
        VesperGlyphLane.joinBytes([
            VesperShardAlpha.trustHead,
            VesperShardBeta.trustMid,
            VesperShardGamma.trustTail
        ])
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
    static var encryptedEndpoint: String {
        VesperGlyphLane.joinBytes([
            VesperShardBeta.sealChunkA,
            VesperShardDelta.sealChunkB,
            VesperShardEpsilon.sealChunkC,
            VesperShardZeta.sealChunkD
        ])
    }
}

struct VesperDerivedKeyRing {
    static var derivedKey: SymmetricKey {
        VesperCipherBox.vesperDeriveSymmetricKey(passphrase: VesperTrustPins.token)
    }
}
