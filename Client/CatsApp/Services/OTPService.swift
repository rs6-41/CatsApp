import UIKit
import CoreImage.CIFilterBuiltins
import SwiftOTP
import CryptoKit

struct OTPService {
    func enrollment(identifier: String) -> (url: URL, secret: String, image: UIImage)? {
        guard !identifier.isEmpty else { return nil }
        let issuer = "CatsApp"
        let secret = base32Encode(Data(SHA256.hash(data: Data(identifier.utf8))))
        guard let url = URL(string: "otpauth://totp/\(issuer):\(identifier)?secret=\(secret)&issuer=\(issuer)&digits=6&period=30&algorithm=SHA1") else { return nil }
        return (url, secret, qrImage(url.absoluteString))
    }

    private func base32Encode(_ data: Data) -> String {
        let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")
        var encoded = ""
        var buffer = 0
        var bitsLeft = 0

        for byte in data {
            buffer <<= 8
            buffer |= Int(byte)
            bitsLeft += 8

            while bitsLeft >= 5 {
                let index = (buffer >> (bitsLeft - 5)) & 0x1F
                encoded.append(alphabet[index])
                bitsLeft -= 5
            }
        }
        if bitsLeft > 0 {
            let index = (buffer << (5 - bitsLeft)) & 0x1F
            encoded.append(alphabet[index])
        }
        return encoded
    }

    //MARK: QRコード生成
    private func qrImage(_ text:String) -> UIImage {
        let qrCodeGenerator = CIFilter.qrCodeGenerator()
        qrCodeGenerator.message = Data(text.utf8)
        qrCodeGenerator.correctionLevel = "H"
        if let outputimage = qrCodeGenerator.outputImage {
            if let cgImage = CIContext().createCGImage(
                outputimage, from: outputimage.extent) {
                return UIImage(cgImage: cgImage)
            }
        }
        return UIImage()
    }

    func generateCode(_ uid: String) -> String {
        if uid.isEmpty { return "" }
        let secretData = Data(SHA256.hash(data: Data(uid.utf8)))
        if let totp = TOTP(
            secret: secretData,
            digits: 6,
            timeInterval: 30,
            algorithm: .sha1
        ) {
            return totp.generate(time: Date()) ?? ""
        } else {
            return ""
        }
    }

}
