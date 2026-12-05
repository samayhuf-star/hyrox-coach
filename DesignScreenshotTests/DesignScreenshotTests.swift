import XCTest

final class DesignScreenshotTests: XCTestCase {
    private var app: XCUIApplication!

    private var appearancePrefix = "appearance"

    /// Writes under the repo’s `shots/<appearance>/` (GitHub Actions does not always forward env to XCTest).
    private var shotsDirectory: URL {
        if let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        let repoRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return repoRoot
            .appendingPathComponent("shots", isDirectory: true)
            .appendingPathComponent(appearancePrefix, isDirectory: true)
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    func testCaptureDesignScreensDark() throws {
        appearancePrefix = ProcessInfo.processInfo.environment["SCREENSHOT_APPEARANCE"] ?? "dark"
        try runAllCaptures()
    }

    func testCaptureDesignScreensLight() throws {
        appearancePrefix = ProcessInfo.processInfo.environment["SCREENSHOT_APPEARANCE"] ?? "light"
        try runAllCaptures()
    }

    private func runAllCaptures() throws {
        try FileManager.default.createDirectory(at: shotsDirectory, withIntermediateDirectories: true)
        try captureOnboardingFlow()
        try captureTodayHome()
        try captureTrainingPlan()
        try captureWorkoutPlayer()
        try captureCoach()
        try capturePaywall()
        try captureDivisionOnboarding()
        try capturePersonalRecords()
        try captureShareCard()
    }

    private func captureOnboardingFlow() throws {
        app.launchArguments = ["-screenshotHarness", "-ephemeralStorage"]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20))
        sleep(2)
        capture("onboarding-welcome")
        tapOnboardingPrimary()
        sleep(1)
        capture("onboarding-level")
        tapOnboardingPrimary()
        sleep(1)
        tapOnboardingPrimary()
        sleep(1)
        tapOnboardingPrimary()
        sleep(1)
        capture("onboarding-rhythm")
        app.terminate()
    }

    private func captureDivisionOnboarding() throws {
        app.launchArguments = ["-screenshotHarness", "-ephemeralStorage", "-onboardingDivisionPage"]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20))
        sleep(2)
        capture("onboarding-division")
        app.terminate()
    }

    private func captureTodayHome() throws {
        launchHarness(["-skipOnboarding", "-skipPaywall", "-seedRaceCountdown"])
        sleep(2)
        capture("today-home")
        app.terminate()
    }

    private func captureTrainingPlan() throws {
        launchHarness(["-skipOnboarding", "-skipPaywall", "-openPlanTab"])
        sleep(2)
        capture("training-plan")
        app.terminate()
    }

    private func captureWorkoutPlayer() throws {
        launchHarness(["-skipOnboarding", "-skipPaywall", "-openWorkoutPlayer"])
        sleep(3)
        capture("workout-player")
        app.terminate()
    }

    private func captureCoach() throws {
        launchHarness(["-skipOnboarding", "-skipPaywall", "-openCoach"])
        sleep(3)
        capture("coach-chat")
        app.terminate()
    }

    private func capturePaywall() throws {
        launchHarness(["-skipOnboarding", "-forcePaywall"])
        sleep(2)
        capture("paywall")
        app.terminate()
    }

    private func capturePersonalRecords() throws {
        launchHarness(["-skipOnboarding", "-skipPaywall", "-openPersonalRecords"])
        sleep(2)
        capture("personal-records")
        app.terminate()
    }

    private func captureShareCard() throws {
        launchHarness(["-skipOnboarding", "-skipPaywall", "-openSharePreview"])
        sleep(2)
        capture("share-card")
        app.terminate()
    }

    private func launchHarness(_ extra: [String]) {
        app.launchArguments = ["-screenshotHarness", "-ephemeralStorage"] + extra
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 25))
    }

    private func tapOnboardingPrimary() {
        let primary = app.buttons["onboarding.primaryAction"]
        if primary.waitForExistence(timeout: 8) {
            primary.tap()
            return
        }
        for title in ["Make it yours", "Continue"] {
            let button = app.buttons[title]
            if button.waitForExistence(timeout: 4) {
                button.tap()
                return
            }
        }
        XCTFail("Onboarding continue control not found")
    }

    private func capture(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let fileName = "\(appearancePrefix)-\(name).png"
        let fileURL = shotsDirectory.appendingPathComponent(fileName)
        try? screenshot.pngRepresentation.write(to: fileURL)
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = fileName
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}