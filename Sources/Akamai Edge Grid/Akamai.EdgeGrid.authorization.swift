import Byte
import CPU
import IETF_RFC_2104
import IETF_RFC_3986
import IETF_RFC_4648
import NIST_FIPS_180

extension Akamai.EdgeGrid {
    public static func authorization(of request: Request, at timestamp: Timestamp, nonce: Nonce, credential: Credential) -> String {
        let stamp = timestamp.description
        var header = ""
        header.reserveCapacity(160 + credential.client.utf8.count + credential.access.utf8.count + nonce.text.utf8.count)
        header += algorithm
        header += " client_token="
        header += credential.client
        header += ";access_token="
        header += credential.access
        header += ";timestamp="
        header += stamp
        header += ";nonce="
        header += nonce.text
        header += ";"
        let signature = code(of: text(for: request, under: header), key: code(of: stamp, key: credential.secret))
        header += "signature="
        header += signature
        return header
    }

    static func text(for request: Request, under header: String) -> String {
        var text = ""
        text.reserveCapacity(64 + request.url.value.utf8.count + header.utf8.count)
        text += request.method
        text += "\t"
        if let scheme = request.url.scheme { text += scheme.value }
        text += "\t"
        if let host = request.url.writtenHost { text += host.text }
        if let port = request.url.port?.description ?? request.url.unheldPort.map(String.init) {
            text += ":"
            text += port
        }
        text += "\t"
        text += request.reference
        text += "\t"
        for (index, header) in request.headers.enumerated() {
            if index > 0 { text += "\t" }
            header.append(to: &text)
        }
        text += "\t"
        if let digest = request.digest { text += digest.bytes.base64.encoded() }
        text += "\t"
        text += header
        return text
    }

    @inline(never)
    static func code(of text: String, key: String) -> String {
        let key = Array(key.utf8)
        CPU.Secret.mark(key.span.bytes)
        let code: [UInt8] = IETF.RFC.`2104`.HMAC(.sha256).code(for: Array(text.utf8), key: key)
        CPU.Secret.release(code.span.bytes)
        return String.base64(code.lazy.map(Byte.init(bitPattern:)))
    }
}
