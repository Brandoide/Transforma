import AppKit
import CoreImage
import UniformTypeIdentifiers
import PDFKit

class ImageConverter: ConverterProtocol {
    func convert(_ task: ConversionTask) async throws -> [URL] {
        let sourceURL = task.sourceURL
        let targetFormat = task.targetFormat
        let outputDirectory = task.outputDirectory ?? sourceURL.deletingLastPathComponent()
        let fileName = sourceURL.deletingPathExtension().lastPathComponent
        
        // 1. Detección PDF a Múltiples Imágenes (Paginación)
        if sourceURL.pathExtension.lowercased() == "pdf" {
            guard let pdfDocument = PDFDocument(url: sourceURL) else {
                throw ConversionError.unreadableFile
            }
            
            var generatedURLs: [URL] = []
            let pageCount = pdfDocument.pageCount
            if pageCount == 0 { throw ConversionError.exportFailed("PDF vacío sin páginas.") }
            
            // Extraer página por página
            for i in 0..<pageCount {
                guard let page = pdfDocument.page(at: i) else { continue }
                let pageRect = page.bounds(for: .mediaBox)
                let nsImage = NSImage(size: pageRect.size)
                
                nsImage.lockFocus()
                if let ctx = NSGraphicsContext.current?.cgContext {
                    ctx.setFillColor(NSColor.white.cgColor)
                    ctx.fill(pageRect)
                    page.draw(with: .mediaBox, to: ctx)
                }
                nsImage.unlockFocus()
                
                // Si es solo 1 página, no le ponemos sufijo. Si son varias, sí.
                let outputName = pageCount == 1 ? fileName : "\(fileName)_pagina\(i+1)"
                let outputURL = outputDirectory.appendingPathComponent(outputName).appendingPathExtension(targetFormat.fileExtension)
                
                let out = try await convertSingle(image: nsImage, targetFormat: targetFormat, outputURL: outputURL)
                generatedURLs.append(out)
            }
            
            return generatedURLs
        }
        
        // 2. Imagen normal (Una sola salida)
        guard let sourceImage = NSImage(contentsOf: sourceURL) else {
            throw ConversionError.unreadableFile
        }
        
        let outputURL = outputDirectory.appendingPathComponent(fileName).appendingPathExtension(targetFormat.fileExtension)
        let out = try await convertSingle(image: sourceImage, targetFormat: targetFormat, outputURL: outputURL)
        return [out]
    }
    
    private func convertSingle(image: NSImage, targetFormat: Format, outputURL: URL) async throws -> URL {
        guard let tiffData = image.tiffRepresentation,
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
            return try await convertCustomFormat(image: image, to: targetFormat, outputURL: outputURL)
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
                        throw ConversionError.exportFailed("No se pudo inicializar la escritura nativa en WebP.")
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
