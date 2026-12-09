import Foundation
import CoreGraphics

struct ItemData: Codable {
    let x: Double
    let y: Double
    let emoji: String
    let onSolution: Bool?

    enum CodingKeys: String, CodingKey {
        case x, y, emoji
        case onSolution = "on_solution"
    }
}

struct Labyrinth: Codable, Identifiable {
    let id: String
    let ageRange: String?
    let difficulty: String
    let theme: String
    var title: String
    var storySetup: String
    var instruction: String
    var ttsInstruction: String
    var characterStart: LabyrinthCharacter
    var characterEnd: LabyrinthCharacter
    var educationalQuestion: String
    var funFact: String
    var completionMessage: String
    let pathData: PathData
    let visualTheme: VisualTheme
    var location: String?
    let audioInstruction: String?
    let audioCompletion: String?
    var audioAnswer: String? = nil
    var itemRule: String?
    let itemEmoji: String?

    enum CodingKeys: String, CodingKey {
        case id
        case ageRange = "age_range"
        case difficulty, theme, title
        case storySetup = "story_setup"
        case instruction
        case ttsInstruction = "tts_instruction"
        case characterStart = "character_start"
        case characterEnd = "character_end"
        case educationalQuestion = "educational_question"
        case funFact = "fun_fact"
        case completionMessage = "completion_message"
        case pathData = "path_data"
        case visualTheme = "visual_theme"
        case location
        case audioInstruction = "audio_instruction"
        case audioCompletion = "audio_completion"
        case audioAnswer = "audio_answer"
        case itemRule = "item_rule"
        case itemEmoji = "item_emoji"
    }
}

extension Labyrinth {
    /// Answer narration is shared by every difficulty variant of a story.
    var answerAudioFilename: String {
        audioAnswer ?? String(format: "denny_%03d_answer.mp3", storyNumber)
    }

    /// Question narration is shared by every difficulty variant of a story.
    var questionAudioFilename: String {
        String(format: "denny_%03d_question.mp3", storyNumber)
    }
}

struct LabyrinthCharacter: Codable {
    let type: String
    let description: String
    let position: String
    var name: String?
    let imageAsset: String?

    enum CodingKeys: String, CodingKey {
        case type, description, position, name
        case imageAsset = "image_asset"
    }
}

struct PathData: Codable {
    let svgPath: String
    let solutionPath: String
    var backgroundImage: String? = nil
    var artwork: MazeArtwork? = nil
    let width: Double
    let complexity: String
    let mazeType: String
    let startPoint: PointData
    let endPoint: PointData
    let segments: [SegmentData]
    let canvasWidth: Double
    let canvasHeight: Double
    let controlPoints: [PointData]?
    let items: [ItemData]?
    let avoidItems: [ItemData]?

    enum CodingKeys: String, CodingKey {
        case svgPath = "svg_path"
        case solutionPath = "solution_path"
        case backgroundImage = "background_image"
        case artwork
        case width, complexity
        case mazeType = "maze_type"
        case startPoint = "start_point"
        case endPoint = "end_point"
        case segments
        case canvasWidth = "canvas_width"
        case canvasHeight = "canvas_height"
        case controlPoints = "control_points"
        case items
        case avoidItems = "avoid_items"
    }
}

struct MazeArtwork: Codable {
    let image: String
    let frame: ArtworkFrame
    let clipPath: String
    let patches: [ArtworkPatch]

    enum CodingKeys: String, CodingKey {
        case image, frame, patches
        case clipPath = "clip_path"
    }
}

struct ArtworkFrame: Codable {
    let x: Double
    let y: Double
    let width: Double
    let height: Double
}

struct ArtworkPatch: Codable {
    let path: String
    let color: String
}

struct PointData: Codable {
    let x: Double
    let y: Double
}

struct SegmentData: Codable {
    let start: PointData
    let end: PointData
}

struct VisualTheme: Codable {
    let backgroundColor: String
    let decorativeElements: [String]

    enum CodingKeys: String, CodingKey {
        case backgroundColor = "background_color"
        case decorativeElements = "decorative_elements"
    }
}

extension Labyrinth {
    /// Bounding box for scaling — uses full canvas for all maze types.
    /// Corridor SVG paths include the entire maze structure (not just the
    /// solution), so a tight box from solution segments would over-zoom.
    var contentBounds: CGRect {
        return CGRect(x: 0, y: 0,
                      width: CGFloat(pathData.canvasWidth),
                      height: CGFloat(pathData.canvasHeight))
    }

    /// Story number parsed from ID: "denny_005_easy" -> 5
    var storyNumber: Int {
        let parts = id.split(separator: "_")
        guard parts.count >= 2, let num = Int(parts[1]) else { return 0 }
        return num
    }

    /// Difficulty level name parsed from ID: "denny_005_easy" -> "easy"
    var levelName: String {
        let parts = id.split(separator: "_")
        guard parts.count >= 3 else { return "" }
        return String(parts.last!)
    }
}

struct LabyrinthManifest: Codable {
    let total: Int
    let packs: [PackInfo]?
    let labyrinths: [ManifestEntry]
}

struct PackInfo: Codable, Identifiable {
    let id: String
    let title: String
    let freeStories: Int
    let stories: [Int]
    var fixedDifficulty: Bool? = nil

    var usesFixedDifficulty: Bool { fixedDifficulty == true }

    enum CodingKeys: String, CodingKey {
        case id, title
        case freeStories = "free_stories"
        case stories
        case fixedDifficulty = "fixed_difficulty"
    }
}

struct ManifestEntry: Codable {
    let id: String
    let difficulty: String
    let story: Int?
    let theme: String
    let title: String
    let location: String?

    enum CodingKeys: String, CodingKey {
        case id, difficulty, story, theme, title, location
    }
}

struct StoryInfo: Identifiable {
    let number: Int
    let title: String
    let location: String
    let characterEnd: String
    let isFree: Bool
    let isAdventure: Bool
    let labyrinthIds: [String]

    var id: Int { number }
}
