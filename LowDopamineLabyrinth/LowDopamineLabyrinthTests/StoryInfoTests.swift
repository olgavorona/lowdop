import XCTest
import AVFoundation
@testable import LowDopamineLabyrinth

private final class NarrationTestPlayer: AVAudioPlayer, @unchecked Sendable {
    var canPlay = true
    var stopped = false
    override func play() -> Bool { canPlay }
    override func stop() { stopped = true }
}

@MainActor
final class NarrationTests: XCTestCase {
    func testRealCompletionAndQuestionPlaybackFinishesInSequence() async {
        let service = TTSService()
        let finished = expectation(description: "Completion followed by question")
        XCTAssertTrue(service.playAudio("denny_041_completion.mp3", then: {
            XCTAssertTrue(service.playAudio("denny_041_question.mp3", then: { finished.fulfill() }))
        }))
        await fulfillment(of: [finished], timeout: 30)
        service.stop()
    }

    private func player() throws -> NarrationTestPlayer {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "denny_041_completion", withExtension: "mp3", subdirectory: "audio"))
        return try NarrationTestPlayer(contentsOf: url)
    }

    func testAllForestQuestionsAreBundledAndDecodable() throws {
        for story in 41...60 {
            let url = try XCTUnwrap(Bundle.main.url(forResource: String(format: "denny_%03d_question", story), withExtension: "mp3", subdirectory: "audio"))
            let audio = try AVAudioPlayer(contentsOf: url)
            XCTAssertGreaterThan(audio.duration, 0.2)
        }
    }

    func testSuccessfulPlaybackRunsQuestionOnce() async throws {
        let audio = try player()
        let service = TTSService(makeAudioPlayer: { _ in audio })
        var count = 0
        XCTAssertTrue(service.playAudio("denny_041_completion.mp3", then: { count += 1 }))
        service.audioPlayerDidFinishPlaying(audio, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        service.audioPlayerDidFinishPlaying(audio, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        XCTAssertEqual(count, 1)
        service.stop()
    }

    func testStoppedPlaybackCannotStartQuestion() async throws {
        let audio = try player()
        let service = TTSService(makeAudioPlayer: { _ in audio })
        var count = 0
        XCTAssertTrue(service.playAudio("denny_041_completion.mp3", then: { count += 1 }))
        service.stop()
        service.audioPlayerDidFinishPlaying(audio, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        XCTAssertEqual(count, 0)
        XCTAssertTrue(audio.stopped)
    }

    func testReplacedPlayerCannotStartNewPlayersQuestion() async throws {
        let old = try player()
        let current = try player()
        var players: [AVAudioPlayer] = [old, current]
        let service = TTSService(makeAudioPlayer: { _ in players.removeFirst() })
        var oldCount = 0
        var currentCount = 0
        XCTAssertTrue(service.playAudio("denny_041_completion.mp3", then: { oldCount += 1 }))
        XCTAssertTrue(service.playAudio("denny_042_completion.mp3", then: { currentCount += 1 }))
        service.audioPlayerDidFinishPlaying(old, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        XCTAssertEqual(oldCount, 0)
        XCTAssertEqual(currentCount, 0)
        service.audioPlayerDidFinishPlaying(current, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        XCTAssertEqual(currentCount, 1)
        service.stop()
    }

    func testFailedPlaybackDoesNotRunQuestion() async throws {
        let audio = try player()
        let service = TTSService(makeAudioPlayer: { _ in audio })
        var count = 0
        XCTAssertTrue(service.playAudio("denny_041_completion.mp3", then: { count += 1 }))
        service.audioPlayerDidFinishPlaying(audio, successfully: false)
        try await Task.sleep(for: .milliseconds(30))
        service.audioPlayerDidFinishPlaying(audio, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        XCTAssertEqual(count, 0)
        service.stop()
    }

    func testPlayFailureIsReportedAndCannotRunQuestion() async throws {
        let audio = try player()
        audio.canPlay = false
        let service = TTSService(makeAudioPlayer: { _ in audio })
        var count = 0
        XCTAssertFalse(service.playAudio("denny_041_completion.mp3", then: { count += 1 }))
        service.audioPlayerDidFinishPlaying(audio, successfully: true)
        try await Task.sleep(for: .milliseconds(30))
        XCTAssertEqual(count, 0)
    }

    func testSeparateQuestionEligibilityFollowsSelectedLanguage() {
        let service = TTSService()
        for language in AppLanguage.allCases {
            service.setLanguage(language)
            XCTAssertEqual(service.isEnglish, language == .english)
        }
    }
}

final class StoryInfoTests: XCTestCase {

    func testStoryInfoCreation() {
        let story = StoryInfo(
            number: 1,
            title: "Denny Finds Mommy Coral",
            location: "sandy_shore",
            characterEnd: "coral",
            isFree: true,
            isAdventure: false,
            labyrinthIds: ["denny_001_easy", "denny_001_medium", "denny_001_hard"]
        )

        XCTAssertEqual(story.id, 1)
        XCTAssertEqual(story.number, 1)
        XCTAssertEqual(story.title, "Denny Finds Mommy Coral")
        XCTAssertEqual(story.location, "sandy_shore")
        XCTAssertEqual(story.characterEnd, "coral")
        XCTAssertTrue(story.isFree)
        XCTAssertFalse(story.isAdventure)
        XCTAssertEqual(story.labyrinthIds.count, 3)
    }

    func testStoryInfoFreeStatus() {
        for storyNum in 1...3 {
            let story = StoryInfo(
                number: storyNum,
                title: "Story \(storyNum)",
                location: "loc",
                characterEnd: "char",
                isFree: storyNum <= 3,
                isAdventure: false,
                labyrinthIds: []
            )
            XCTAssertTrue(story.isFree, "Story \(storyNum) should be free")
        }

        let story4 = StoryInfo(
            number: 4,
            title: "Story 4",
            location: "loc",
            characterEnd: "char",
            isFree: false,
            isAdventure: false,
            labyrinthIds: []
        )
        XCTAssertFalse(story4.isFree, "Story 4 should not be free")
    }

    func testStoryInfoAdventureStatus() {
        let normalStory = StoryInfo(
            number: 4,
            title: "Story 4",
            location: "loc",
            characterEnd: "char",
            isFree: false,
            isAdventure: false,
            labyrinthIds: []
        )
        XCTAssertFalse(normalStory.isAdventure)

        let adventureStory = StoryInfo(
            number: 41,
            title: "Story 41",
            location: "loc",
            characterEnd: "char",
            isFree: false,
            isAdventure: true,
            labyrinthIds: []
        )
        XCTAssertTrue(adventureStory.isAdventure)
    }
}

final class LabyrinthModelTests: XCTestCase {

    private func makeLabyrinth(id: String) -> Labyrinth {
        Labyrinth(
            id: id,
            ageRange: nil,
            difficulty: "easy",
            theme: "ocean",
            title: "Test",
            storySetup: "Story",
            instruction: "Go",
            ttsInstruction: "Go",
            characterStart: LabyrinthCharacter(type: "crab", description: "Denny", position: "bottom_left", name: "Denny", imageAsset: "denny"),
            characterEnd: LabyrinthCharacter(type: "fish", description: "Finn", position: "top_right", name: "Finn", imageAsset: "finn"),
            educationalQuestion: "Q?",
            funFact: "Fact",
            completionMessage: "Done!",
            pathData: PathData(
                svgPath: "M0,0 L100,100",
                solutionPath: "M0,0 L100,100",
                width: 30,
                complexity: "easy",
                mazeType: "grid",
                startPoint: PointData(x: 0, y: 0),
                endPoint: PointData(x: 100, y: 100),
                segments: [SegmentData(start: PointData(x: 0, y: 0), end: PointData(x: 100, y: 100))],
                canvasWidth: 600,
                canvasHeight: 500,
                controlPoints: nil,
                items: nil,
                avoidItems: nil
            ),
            visualTheme: VisualTheme(backgroundColor: "#4A90E2", decorativeElements: []),
            location: nil,
            audioInstruction: nil,
            audioCompletion: nil,
            itemRule: nil,
            itemEmoji: nil
        )
    }

    func testStoryNumberParsedFromId() {
        let lab = makeLabyrinth(id: "denny_005_easy")
        XCTAssertEqual(lab.storyNumber, 5)
    }

    func testLevelNameParsedFromId() {
        let lab = makeLabyrinth(id: "denny_005_easy")
        XCTAssertEqual(lab.levelName, "easy")
    }

    func testStoryNumberFromVariousIds() {
        let lab1 = makeLabyrinth(id: "denny_001_easy")
        XCTAssertEqual(lab1.storyNumber, 1)

        let lab20 = makeLabyrinth(id: "denny_020_hard")
        XCTAssertEqual(lab20.storyNumber, 20)

        let lab10 = makeLabyrinth(id: "denny_010_medium")
        XCTAssertEqual(lab10.storyNumber, 10)
    }

    func testStoryNumberFromInvalidIdReturnsZero() {
        let lab = makeLabyrinth(id: "invalid")
        XCTAssertEqual(lab.storyNumber, 0)
    }

    func testLevelNameFromInvalidIdReturnsEmpty() {
        let lab = makeLabyrinth(id: "invalid")
        // Single component with no underscores should return empty
        XCTAssertEqual(lab.levelName, "")
    }

    func testLevelNameVariants() {
        let easy = makeLabyrinth(id: "denny_001_easy")
        XCTAssertEqual(easy.levelName, "easy")

        let medium = makeLabyrinth(id: "denny_010_medium")
        XCTAssertEqual(medium.levelName, "medium")

        let hard = makeLabyrinth(id: "denny_020_hard")
        XCTAssertEqual(hard.levelName, "hard")
    }
}
