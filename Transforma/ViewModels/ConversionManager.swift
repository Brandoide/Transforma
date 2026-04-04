import Foundation
import Combine

@MainActor
class ConversionManager: ObservableObject {
    @Published var tasks: [ConversionTask] = []
    @Published var customOutputDirectory: URL?
    
    func addFiles(_ urls: [URL], targetFormat: Format) {
        for url in urls {
            let task = ConversionTask(sourceURL: url, targetFormat: targetFormat, outputDirectory: customOutputDirectory)
            tasks.append(task)
        }
    }
    
    func removeTask(id: UUID) {
        tasks.removeAll { $0.id == id }
    }
    
    func updatePendingTasksFormat(to format: Format) {
        for i in 0..<tasks.count {
            if tasks[i].state == .pending {
                tasks[i].targetFormat = format
            }
        }
    }
    
    func processPendingTasks() {
        // Update any pending tasks with the current global custom output folder if it changed
        for i in 0..<tasks.count {
            if tasks[i].state == .pending {
                tasks[i].outputDirectory = customOutputDirectory
            }
        }
        
        let pendingTasks = tasks.filter { $0.state == .pending }
        for task in pendingTasks {
            updateTaskState(id: task.id, state: .inProgress)
            
            Task {
                do {
                    let converter = getConverter(for: task.targetFormat)
                    let outputURLs = try await converter.convert(task)
                    updateTaskState(id: task.id, state: .completed(outputURLs))
                } catch let error as ConversionError {
                    updateTaskState(id: task.id, state: .error(error.localizedDescription))
                } catch {
                    updateTaskState(id: task.id, state: .error(error.localizedDescription))
                }
            }
        }
    }
    
    private func updateTaskState(id: UUID, state: TaskState) {
        if let index = tasks.firstIndex(where: { $0.id == id }) {
            tasks[index].state = state
            if case .completed = state {
                tasks[index].progress = 1.0
            }
        }
    }
    
    private func getConverter(for format: Format) -> ConverterProtocol {
        switch format.category {
        case .image:
            return ImageConverter()
        case .document:
            return DocumentConverter()
        case .audio, .video:
            return MediaConverter()
        }
    }
    
    func clearCompleted() {
        tasks.removeAll { 
            if case .completed = $0.state { return true }
            return false
        }
    }
}
