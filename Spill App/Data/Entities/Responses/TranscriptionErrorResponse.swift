//
//  TranscriptionErrorResponse.swift
//  SpillApp
//
//  Created by Ashutosh Bhatt on 26/11/26.
//

//error": {
//    "message": "Could not parse multipart form",
//    "type": "invalid_request_error",
//    "param": null,
//    "code": null
//}

struct OpenAITranscriptionErrorResponse: Decodable {
    let error: OpenAITranscriptionError
}

struct OpenAITranscriptionError: Decodable {
    let message: String
    let type: String
}
