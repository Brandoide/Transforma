import SwiftUI
import QuickLookThumbnailing

struct TaskRowView: View {
    let task: ConversionTask
    
    @State private var thumbnail: NSImage?
    
    var body: some View {
        HStack(spacing: 12) {
            // Carga de Miniatura
            if let thumbnail = thumbnail {
                Image(nsImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                Image(systemName: iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(iconColor)
                    .frame(width: 36, height: 36)
            }
            
            VStack(alignment: .leading) {
                Text(task.sourceURL.lastPathComponent)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                Text(statusText)
                    .font(.caption)
                    .foregroundColor(task.state == .pending ? .secondary : (task.state == .inProgress ? .accentColor : .secondary))
            }
            
            Spacer()
            
            statusIndicator
        }
        .padding(8)
        // Efecto Liquid Glass / Material traslúcido para los elementos de la lista
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onAppear {
            loadThumbnail()
        }
    }
    
    private func loadThumbnail() {
        
        // Obtenemos una vista previa nativa muy optimizada con QuickLook
        let size = CGSize(width: 100, height: 100)
        let request = QLThumbnailGenerator.Request(fileAt: task.sourceURL, size: size, scale: NSScreen.main?.backingScaleFactor ?? 1, representationTypes: .thumbnail)
        
        Task {
            do {
                let generated = try await QLThumbnailGenerator.shared.generateBestRepresentation(for: request)
                await MainActor.run {
                    self.thumbnail = generated.nsImage
                }
            } catch {
                // Falla silenciosamente y se mantendrá el iconName genérico
            }
        }
    }
    
    private var iconName: String {
        switch task.targetFormat.category {
        case .image: return "photo.fill"
        case .document: return "doc.text.fill"
        case .audio: return "waveform"
        case .video: return "film.fill"
        }
    }
    
    private var iconColor: Color {
        switch task.state {
        case .error: return .red
        case .completed(_): return .green
        default: return .accentColor
        }
    }
    
    private var statusText: String {
        switch task.state {
        case .error(let error): return error
        case .pending: return "Conversión a \(task.targetFormat.rawValue.uppercased())"
        case .inProgress: return "Convirtiendo..."
        case .completed(let urls): return urls.count > 1 ? "Completado (\(urls.count) páginas)" : "Completado"
        }
    }
    
    @ViewBuilder
    private var statusIndicator: some View {
        switch task.state {
        case .pending:
            Image(systemName: "clock")
                .foregroundColor(.secondary)
        case .inProgress:
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(0.6)
        case .completed(_):
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        case .error:
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundColor(.red)
        }
    }
}
