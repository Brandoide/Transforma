import Foundation

enum FormatCategory: String, CaseIterable, Identifiable {
    case image = "Imagen"
    case document = "Documento"
    case audio = "Audio"
    case video = "Video"
    
    var id: String { self.rawValue }
    
    var formats: [Format] {
        switch self {
        case .image: return [.png, .jpg, .webp, .heic, .tiff, .bmp]
        case .document: return [.pdf, .docx, .txt, .rtf, .markdown]
        case .audio: return [.mp3, .aac, .wav, .flac, .m4a]
        case .video: return [.mp4, .mov, .avi, .mkv, .webm]
        }
    }
}

enum Format: String, CaseIterable, Identifiable {
    case png, jpg, webp, heic, tiff, bmp
    case pdf, docx, txt, rtf, markdown = "md"
    case mp3, aac, wav, flac, m4a
    case mp4, mov, avi, mkv, webm
    
    var id: String { self.rawValue }
    
    var fileExtension: String {
        return self.rawValue.lowercased()
    }
    
    var category: FormatCategory {
        if FormatCategory.image.formats.contains(self) { return .image }
        if FormatCategory.document.formats.contains(self) { return .document }
        if FormatCategory.audio.formats.contains(self) { return .audio }
        return .video
    }
}
