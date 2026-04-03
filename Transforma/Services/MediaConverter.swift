import AVFoundation

class MediaConverter: ConverterProtocol {
    func convert(_ task: ConversionTask) async throws -> URL {
        let sourceURL = task.sourceURL
        let targetFormat = task.targetFormat
        let outputDirectory = task.outputDirectory ?? sourceURL.deletingLastPathComponent()
        let fileName = sourceURL.deletingPathExtension().lastPathComponent
        let outputURL = outputDirectory.appendingPathComponent(fileName).appendingPathExtension(targetFormat.fileExtension)
        
        let asset = AVURLAsset(url: sourceURL)
        
        let outputFileType: AVFileType
        var presetName = AVAssetExportPresetHighestQuality
        
        switch targetFormat {
        case .mp4:
            outputFileType = .mp4
        case .mov:
            outputFileType = .mov
        case .m4a:
            outputFileType = .m4a
            presetName = AVAssetExportPresetAppleM4A
        default:
            throw ConversionError.exportFailed("macOS no posee conversores AVFoundation nativos para escribir \(targetFormat.rawValue.uppercased()). Usa MP4, MOV o M4A.")
        }
        
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: presetName) else {
            throw ConversionError.exportFailed("No se pudo iniciar AVAssetExportSession")
        }
        
        exportSession.shouldOptimizeForNetworkUse = true
        
        if #available(macOS 15.0, *) {
            try await exportSession.export(to: outputURL, as: outputFileType)
        } else {
            exportSession.outputURL = outputURL
            exportSession.outputFileType = outputFileType
            await exportSession.export()
            
            if let error = exportSession.error {
                throw ConversionError.exportFailed(error.localizedDescription)
            }
            if exportSession.status != .completed {
                throw ConversionError.exportFailed("La conversión falló con estado interno (\(exportSession.status.rawValue))")
            }
        }
        
        return outputURL
    }
}
