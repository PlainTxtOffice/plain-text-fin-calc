import Testing
@testable import PlainTextFinCalc

struct BuildChannelTests {
    /// Unit tests run a Debug build without the launch argument, so the
    /// TestFlight feedback button stays hidden.
    @Test func debugBuildWithoutTheArgumentIsNotTestFlight() async {
        #expect(await BuildChannel.isTestFlight() == false)
    }

    @Test func launchArgumentName() {
        #expect(BuildChannel.testFlightArgument == "-showTestFlightFeedback")
    }
}
