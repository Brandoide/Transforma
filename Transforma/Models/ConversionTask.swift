import Foundation

enum TaskState: Equatable {
    case pending
    case inProgress
    case completed([URL]) // The output URLs
    case error(String)
    
    static func == (lhs: TaskState, rhs: TaskState) -> Bool {
        switch (lhs, rhs) {
        case (.pending, .pending): return true
        case (.inProgress, .inProgress): return true
        case (.completed(let l), .completed(let r)): return l == r
        case (.error(let l), .error(let r)): return l == r
        default: return false
        }
    }
}

struct ConversionTask: Identifiable, Equatable {
    let id: UUID
    let sourceURL: URL
    var targetFormat: Format
    var state: TaskState
    var progress: Double // 0.0 to 1.0
    var outputDirectory: URL? // Nil means same directory as sourceURL
    
    init(id: UUID = UUID(), sourceURL: URL, targetFormat: Format, state: TaskState = .pending, progress: Double = 0.0, outputDirectory: URL? = nil) {
        self.id = id
        self.sourceURL = sourceURL
        self.targetFormat = targetFormat
        self.state = state
        self.progress = progress
        self.outputDirectory = outputDirectory
    }
}
