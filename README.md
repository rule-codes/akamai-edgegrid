# akamai-edgegrid

Use this package when a program calls an Akamai API and has to sign its requests with EdgeGrid.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/akamai-edgegrid", branch: "main")`
- `.product(name: "Akamai Edge Grid", package: "akamai-edgegrid")`
- `.product(name: "Akamai Edge Grid HTTP Client", package: "akamai-edgegrid")`, which needs `traits: ["HTTPClient"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Akamai Edge Grid` (library)
- `Akamai Edge Grid HTTP Client` (library)

## Traits

- `HTTPClient`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Left out

- Reading an `.edgerc` file: a credential is made from its three values.
- Signing the request of a redirect that the transport follows by itself. Give the client a transport that leaves redirects to the client, and send the next request through the signing client.

## Notice

EdgeGrid has no published standard document. This package follows Akamai's own clients, chiefly [AkamaiOPEN-edgegrid-python](https://github.com/akamai/AkamaiOPEN-edgegrid-python) at `f6192d0bd498`, and its tests hold the requests and signatures of that client's suite, which is licensed under the Apache License 2.0. Only the body of a POST is signed, and of that at most the first 131,072 bytes. This package is independent of Akamai, which neither makes nor endorses it.
