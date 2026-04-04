import Foundation

protocol ConverterProtocol {
    func convert(_ task: ConversionTask) async throws -> [URL]
}
