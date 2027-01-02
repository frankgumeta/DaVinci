import Foundation
import Testing
import UIKit
@testable import DaVinciComponents

@Suite("Performance Baselines", .serialized)
struct DSPerformanceBaselineTests {

    @Test(.timeLimit(.minutes(5)))
    func imageCacheHandlesSustainedLRUTraffic() async {
        let image = DSDecodedImage(
            data: Data([0]),
            image: UIImage(),
            pixelWidth: 1,
            pixelHeight: 1,
            memoryCost: 5
        )

        let samples = await DSPerformanceSamples.measureAsync {
            let cache = DSImageCache(costLimit: 2_000_000)
            for index in 0..<5_000 {
                let key = DSImageRequestKey(
                    url: URL(string: "https://example.com/\(index % 200).png")!,
                    loaderIdentity: "performance"
                )
                await cache.insert(image, for: key)
                _ = await cache.image(for: key)
            }
            #expect(await cache.count == 200)
        }

        samples.report("Image cache")
        #expect(samples.median < .seconds(3), "Cache baseline regressed: \(samples.median)")
    }

    @Test(.timeLimit(.minutes(5)))
    func imageDecoderMaintainsThroughputBaseline() async throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 512, height: 512),
            format: format
        )
        let data = renderer.pngData { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 512, height: 512))
        }
        let samples = try await DSPerformanceSamples.measureAsync {
            for _ in 0..<10 {
                _ = try await DSImageDecoder.decode(
                    data,
                    maximumPayloadBytes: 5_000_000,
                    maximumPixelCount: 1_000_000
                )
            }
        }

        samples.report("Image decoder")
        #expect(samples.median < .seconds(5), "Decoder baseline regressed: \(samples.median)")
    }
}
