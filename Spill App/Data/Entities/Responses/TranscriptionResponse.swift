//
//  TranscriptionResponse.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 26/11/26.
//

// Helper for decoding OpenAI's JSON response: { "text": "..." }
struct TranscriptionResponse: Decodable {
    let text: String
}
