import Foundation

enum ConversionError: LocalizedError {
    case unsupportedFormat
    case fileNotFound
    case unreadableFile
    case writeFailed
    case exportFailed(String)
    case notImplementedYet(String)
    case cancelled
    
    var errorDescription: String? {
        switch self {
        case .unsupportedFormat: return "El formato no es compatible."
        case .fileNotFound: return "No se encontró el archivo origen."
        case .unreadableFile: return "El archivo no se pudo leer."
        case .writeFailed: return "Falló la escritura del archivo convertido."
        case .exportFailed(let reason): return "Error en la conversión: \(reason)"
        case .notImplementedYet(let format): return "La conversión a \(format) estará disponible próximamente."
        case .cancelled: return "Conversión cancelada."
        }
    }
}
