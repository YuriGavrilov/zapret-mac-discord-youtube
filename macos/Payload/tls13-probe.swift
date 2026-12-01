import Foundation
import Network
import Security
import Darwin

guard CommandLine.arguments.count == 3 else {
    exit(EXIT_FAILURE)
}

let hostname = CommandLine.arguments[1]
let address = CommandLine.arguments[2]
let tls = NWProtocolTLS.Options()
sec_protocol_options_set_min_tls_protocol_version(tls.securityProtocolOptions, .TLSv13)
sec_protocol_options_set_max_tls_protocol_version(tls.securityProtocolOptions, .TLSv13)
hostname.withCString {
    sec_protocol_options_set_tls_server_name(tls.securityProtocolOptions, $0)
}

let parameters = NWParameters(tls: tls, tcp: NWProtocolTCP.Options())
let endpoint = NWEndpoint.hostPort(
    host: NWEndpoint.Host(address),
    port: NWEndpoint.Port(rawValue: 443)!
)
let connection = NWConnection(to: endpoint, using: parameters)
let queue = DispatchQueue(label: "io.github.flowseal.zapretmac.tls13-probe")
let finished = DispatchSemaphore(value: 0)
var result = EXIT_FAILURE

connection.stateUpdateHandler = { state in
    switch state {
    case .ready:
        let request = Data("GET / HTTP/1.1\r\nHost: \(hostname)\r\nConnection: close\r\n\r\n".utf8)
        connection.send(content: request, completion: .contentProcessed { error in
            if error != nil {
                finished.signal()
                return
            }
            connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { content, _, _, _ in
                if let content, !content.isEmpty {
                    result = EXIT_SUCCESS
                }
                finished.signal()
            }
        })
    case .failed, .cancelled:
        finished.signal()
    default:
        break
    }
}

connection.start(queue: queue)
if finished.wait(timeout: .now() + 6) == .timedOut {
    connection.cancel()
} else {
    connection.cancel()
    exit(result)
}
exit(EXIT_FAILURE)
