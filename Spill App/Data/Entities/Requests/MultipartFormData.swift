//
//  MultipartFormData.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 25/11/26.
//
import Foundation

struct MultipartFormData: Encodable {
    let boundary: String
    private var body = Data()
    private let lineBreak = "\r\n"
    
    init(boundary: String = "Boundary-\(UUID().uuidString)") {
        self.boundary = boundary
    }
    
    var contentType: String {
        return "multipart/form-data; boundary=\(boundary)"
    }
    
    mutating func addTextField(named name: String, value: String) {
        body.append("--\(boundary)\(lineBreak)")
        body.append("Content-Disposition: form-data; name=\"\(name)\"\(lineBreak)\(lineBreak)")
        body.append("\(value)\(lineBreak)")
    }
    
    mutating func addFileField(named name: String, fileName: String, mimeType: String, data: Data) {
        body.append("--\(boundary)\(lineBreak)")
        body.append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(fileName)\"\(lineBreak)")
        body.append("Content-Type: \(mimeType)\(lineBreak)\(lineBreak)")
        body.append(data)
        body.append(lineBreak)
    }
    
    func finalize() -> Data {
        var finalData = body
        finalData.append("--\(boundary)--\(lineBreak)")
        return finalData
    }
    
    enum CodingKeys: CodingKey {
        case boundary
        case body
        case lineBreak
    }
    
    func encode(to encoder: any Encoder) throws {
    }
}
