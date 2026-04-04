import AppKit
import PDFKit

class DocumentConverter: ConverterProtocol {
    func convert(_ task: ConversionTask) async throws -> [URL] {
        let sourceURL = task.sourceURL
        let targetFormat = task.targetFormat
        let outputDirectory = task.outputDirectory ?? sourceURL.deletingLastPathComponent()
        let fileName = sourceURL.deletingPathExtension().lastPathComponent
        let outputURL = outputDirectory.appendingPathComponent(fileName).appendingPathExtension(targetFormat.fileExtension)
        
        if targetFormat == .pdf {
            let res = try await convertToPDF(from: sourceURL, to: outputURL)
            return [res]
        }
        
        throw ConversionError.notImplementedYet(targetFormat.rawValue.uppercased())
    }
    
    private func convertToPDF(from sourceURL: URL, to outputURL: URL) async throws -> URL {
        return try await MainActor.run {
            let attrString: NSAttributedString
            do {
                if sourceURL.pathExtension.lowercased() == "rtf" {
                    attrString = try NSAttributedString(url: sourceURL, options: [.documentType: NSAttributedString.DocumentType.rtf], documentAttributes: nil)
                } else {
                    let string = try String(contentsOf: sourceURL, encoding: .utf8)
                    attrString = NSAttributedString(string: string, attributes: [.font: NSFont.systemFont(ofSize: 12)])
                }
            } catch {
                throw ConversionError.unreadableFile
            }

            let frame = NSRect(x: 0, y: 0, width: 612, height: 792) // US Letter
            let textView = NSTextView(frame: frame)
            textView.textStorage?.setAttributedString(attrString)
            textView.isHorizontallyResizable = false
            textView.isVerticallyResizable = true
            textView.sizeToFit()

            do {
                let pdfData = NSMutableData()
                guard let consumer = CGDataConsumer(data: pdfData as CFMutableData) else {
                    throw ConversionError.exportFailed("Consumer falló")
                }
                var mediaBox = CGRect(x: 0, y: 0, width: 612, height: 792)
                guard let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
                    throw ConversionError.exportFailed("Contexto falló")
                }
                
                // Very basic 1-page drawing for v1.0 layout, could be improved with NSPrintOperation directly later
                context.beginPage(mediaBox: &mediaBox)
                let cgContext = NSGraphicsContext(cgContext: context, flipped: textView.isFlipped)
                NSGraphicsContext.current = cgContext
                
                textView.draw(textView.bounds)
                
                NSGraphicsContext.current = nil
                context.endPage()
                context.closePDF()
                
                try pdfData.write(to: outputURL, options: .atomic)
                return outputURL
            } catch {
                throw ConversionError.writeFailed
            }
        }
    }
}
