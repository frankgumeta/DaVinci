import Testing

/// Wall-clock samples of one repeated workload.
///
/// Budgets are compared with the median. A shared CI machine can pause for
/// seconds at a time, which lands on a few samples and dominates any high
/// percentile, while a real regression slows every sample and moves the median.
struct DSPerformanceSamples {

    private static let warmupIterations = 5
    private static let measurementIterations = 20

    let values: [Duration]

    init(_ values: [Duration]) {
        precondition(!values.isEmpty)
        self.values = values.sorted()
    }

    var median: Duration { values[values.count / 2] }

    /// The slowest sample is reported for diagnosis only.
    func report(_ name: String) {
        print("\(name): median=\(median), slowest=\(values[values.count - 1])")
    }

    static func measure(_ operation: () -> Void) -> Self {
        for _ in 0..<warmupIterations { operation() }
        let clock = ContinuousClock()
        return Self((0..<measurementIterations).map { _ in clock.measure(operation) })
    }

    static func measureAsync(
        isolation: isolated (any Actor)? = #isolation,
        _ operation: () async throws -> Void
    ) async rethrows -> Self {
        for _ in 0..<warmupIterations { try await operation() }

        let clock = ContinuousClock()
        var values: [Duration] = []
        for _ in 0..<measurementIterations {
            let start = clock.now
            try await operation()
            values.append(start.duration(to: clock.now))
        }
        return Self(values)
    }
}

@Suite("Performance Samples")
struct DSPerformanceSamplesTests {

    @Test func isolatedStallsDoNotMoveTheMedian() {
        let samples = DSPerformanceSamples(
            Array(repeating: .seconds(1), count: 14) + Array(repeating: .seconds(30), count: 6)
        )
        #expect(samples.median == .seconds(1))
    }

    @Test func sustainedSlowdownsMoveTheMedian() {
        let samples = DSPerformanceSamples(
            Array(repeating: .seconds(1), count: 6) + Array(repeating: .seconds(4), count: 14)
        )
        #expect(samples.median == .seconds(4))
    }
}
