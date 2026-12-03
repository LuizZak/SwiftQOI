# SwiftQOI

A Swift encoder and decoder implementation of the [The Quite OK Image Format](https://qoiformat.org/) specification.

Implements [Version 1.0](https://qoiformat.org/qoi-specification.pdf) of the specification from 2022-01-05.

Decoding:

```swift
let data: Data = ...
let image = try QoiDecoder.decode(fromData: data)
image.pixels // Do something with pixel data
```

Encoding:

```swift
let image: QoiImage = ...
let data: Data = try QoiEncoder.encode(image)
```
