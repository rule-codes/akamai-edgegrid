#if HTTPClient
    public import Akamai_Edge_Grid
    import Byte
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_3986
    public import IETF_RFC_9110

    extension HTTP.Client {
        public func signed(
            by credential: Akamai.EdgeGrid.Credential,
            headers names: [IETF.RFC.`9110`.Field.Name] = [],
            now: @escaping @Sendable () -> Int,
            nonce: @escaping @Sendable () -> Akamai.EdgeGrid.Nonce
        ) -> Self {
            prepared(knowing: { request, presence throws(HTTP.Client.Error) in
                guard case .resource(let uri) = request.target, let base = uri.base else { throw .malformed }
                let method = request.method.description
                if case .streamed = presence, request.content == nil, method == "POST" { throw .streamedBody }
                let headers = names.compactMap { name -> Akamai.EdgeGrid.Header? in
                    let values = request.headers[name].map(\.description)
                    return values.isEmpty ? nil : Akamai.EdgeGrid.Header(name.description, values.joined(separator: ", "))
                }
                guard
                    let signed = Akamai.EdgeGrid.Request(
                        method: method,
                        url: uri,
                        headers: headers,
                        content: (request.content ?? []).map(\.bitPattern)
                    )
                else { throw .malformed }
                let authorization = Akamai.EdgeGrid.authorization(of: signed, at: .init(epoch: .seconds(now())), nonce: nonce(), credential: credential)
                var request = request
                request.target = .resource(IETF.RFC.`3986`.URI(unchecked: base.value + signed.reference))
                request.headers.remove(.authorization)
                request.headers.append(IETF.RFC.`9110`.Field(name: .authorization, value: .init(unchecked: authorization)))
                return request
            })
        }
    }
#endif
