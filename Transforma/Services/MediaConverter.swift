import Foundation
import CoreMedia

class MediaConverter: ConverterProtocol {
    func convert(_ task: ConversionTask) async throws -> [URL] {
        let sourceURL = task.sourceURL
        let targetFormat = task.targetFormat
        let outputDirectory = task.outputDirectory ?? sourceURL.deletingLastPathComponent()
        let fileName = sourceURL.deletingPathExtension().lastPathComponent
        let outputURL = outputDirectory.appendingPathComponent(fileName).appendingPathExtension(targetFormat.fileExtension)
        
        // Verifica si ffmpeg se agregó correctamente por el usuario
        guard let ffmpegPath = Bundle.main.path(forResource: "ffmpeg", ofType: nil) else {
            throw ConversionError.exportFailed("Motor FFmpeg no anclado a la aplicación. Verifica Copy Bundle Resources.")
        }
        
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: ffmpegPath)
        
        process.arguments = [
            "-y",                     // Sobrescribir sin preguntar
            "-i", sourceURL.path,     // Archivo original de entrada
            // Al omitir codecs, FFmpeg selecciona nativamente el mejor codec para el container destino!
            outputURL.path            // Archivo de salida
        ]
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            process.terminationHandler = { p in
                if p.terminationStatus == 0 {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: ConversionError.exportFailed("Surgió un error al transcodificar a \(targetFormat.rawValue.uppercased())"))
                }
            }
            
            do {
                try process.run()
            } catch {
                continuation.resume(throwing: ConversionError.exportFailed("No se pudo encender el motor de conversión."))
            }
        }
        
        return [outputURL]
    }
}
