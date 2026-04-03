import AppKit
import CoreImage
import UniformTypeIdentifiers

class ImageConverter: ConverterProtocol {
    func convert(_ task: ConversionTask) async throws -> URL {
        let sourceURL = task.sourceURL
        let targetFormat = task.targetFormat
        let outputDirectory = task.outputDirectory ?? sourceURL.deletingLastPathComponent()
        let fileName = sourceURL.deletingPathExtension().lastPathComponent
        let outputURL = outputDirectory.appendingPathComponent(fileName).appendingPathExtension(targetFormat.fileExtension)
        
        guard let sourceImage = NSImage(contentsOf: sourceURL),
              let tiffData = sourceImage.tiffRepresentation,
              let bitmapImage = NSBitmapImageRep(data: tiffData) else {
            throw ConversionError.unreadableFile
        }
        
        let fileType: NSBitmapImageRep.FileType
        let properties: [NSBitmapImageRep.PropertyKey: Any] = [:]
        
        switch targetFormat {
        case .png:
            fileType = .png
        case .jpg:
            fileType = .jpeg
        case .tiff:
            fileType = .tiff
        case .bmp:
            fileType = .bmp
        case .webp, .heic:
            return try await convertCustomFormat(image: sourceImage, to: targetFormat, outputURL: outputURL)
        default:
            throw ConversionError.unsupportedFormat
        }
        
        if let data = bitmapImage.representation(using: fileType, properties: properties) {
            do {
                try data.write(to: outputURL, options: .atomic)
                return outputURL
            } catch {
                throw ConversionError.exportFailed(error.localizedDescription)
            }
        } else {
             throw ConversionError.exportFailed("No se pudo extraer la representación en el formato \(targetFormat.rawValue).")
        }
    }
    
    private func convertCustomFormat(image: NSImage, to targetFormat: Format, outputURL: URL) async throws -> URL {
        guard let tiffData = image.tiffRepresentation,
              let ciImage = CIImage(data: tiffData) else {
            throw ConversionError.unreadableFile
        }
        
        let context = CIContext()
        let colorSpace = ciImage.colorSpace ?? CGColorSpaceCreateDeviceRGB()
        
        do {
            if targetFormat == .heic {
                try context.writeHEIFRepresentation(of: ciImage, to: outputURL, format: .RGBA8, colorSpace: colorSpace, options: [:])
                return outputURL
            } else if targetFormat == .webp {
                if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
                    guard let destination = CGImageDestinationCreateWithURL(outputURL as CFURL, UTType.webP.identifier as CFString, 1, nil) else {
                        throw ConversionError.exportFailed("No se pudo inicializar la escritura en WebP.")
                    }
                    CGImageDestinationAddImage(destination, cgImage, nil)
                    if !CGImageDestinationFinalize(destination) {
                        throw ConversionError.writeFailed
                    }
                    return outputURL
                } else {
                    throw ConversionError.exportFailed("Error renderizando imagen base.")
                }
            }
        } catch {
            throw ConversionError.exportFailed(error.localizedDescription)
        }
        
        throw ConversionError.unsupportedFormat
    }
}
