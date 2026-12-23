import AVFoundation
import Foundation

// From FilmNativeTTS: swiftc Classes/SpeechAudioFileWriter.swift Tests/SpeechAudioFileWriterTests.swift -o /tmp/speech-audio-tests && /tmp/speech-audio-tests
@main
struct SpeechAudioFileWriterTests {
  static func main() {
    let tests = [
      ("Int16 speech", testInt16Speech),
      ("Float32 speech", testFloat32Speech),
      ("Interleaved speech", testInterleavedSpeech),
      ("Incompatible buffer", testIncompatibleBufferIsRejected),
    ]
    var failures = 0
    for (name, test) in tests {
      do {
        try test()
        print("PASS: \(name)")
      } catch {
        failures += 1
        print("FAIL: \(name): \(error)")
      }
    }
    if failures > 0 { exit(1) }
  }

  enum Failure: Error {
    case unexpected(String)
  }

  static func check(_ condition: Bool, _ message: String) throws {
    guard condition else { throw Failure.unexpected(message) }
  }

  static func testInt16Speech() throws {
    try assertSpeechRoundTrip(format: .pcmFormatInt16, sampleRate: 22050, interleaved: false)
  }

  static func testFloat32Speech() throws {
    try assertSpeechRoundTrip(format: .pcmFormatFloat32, sampleRate: 24000, interleaved: false)
  }

  static func testInterleavedSpeech() throws {
    try assertSpeechRoundTrip(format: .pcmFormatInt16, sampleRate: 44100, interleaved: true)
  }

  static func testIncompatibleBufferIsRejected() throws {
    let url = temporaryAudioURL()
    defer { try? FileManager.default.removeItem(at: url) }
    let first = try makeBuffer(format: .pcmFormatFloat32, sampleRate: 24000, interleaved: false)
    let incompatible = try makeBuffer(format: .pcmFormatInt16, sampleRate: 22050, interleaved: false)
    var output: AVAudioFile?

    try appendSpeechAudioBuffer(first, to: &output, at: url)
    do {
      try appendSpeechAudioBuffer(incompatible, to: &output, at: url)
      throw Failure.unexpected("Mismatched PCM was accepted")
    } catch SpeechAudioFileError.incompatibleFormat {
      try check(output?.length == AVAudioFramePosition(first.frameLength), "Invalid buffer changed file length")
    }
  }

  private static func assertSpeechRoundTrip(
    format: AVAudioCommonFormat, sampleRate: Double, interleaved: Bool
  ) throws {
    let url = temporaryAudioURL()
    defer { try? FileManager.default.removeItem(at: url) }
    let buffer = try makeBuffer(format: format, sampleRate: sampleRate, interleaved: interleaved)
    var output: AVAudioFile?

    try appendSpeechAudioBuffer(buffer, to: &output, at: url)
    try check(output?.processingFormat == buffer.format, "Writer format differs from source")
    try appendSpeechAudioBuffer(buffer, to: &output, at: url)
    output = nil

    let reader = try AVAudioFile(forReading: url, commonFormat: format, interleaved: interleaved)
    try check(reader.fileFormat.commonFormat == format, "File PCM format changed")
    try check(reader.fileFormat.sampleRate == sampleRate, "Sample rate changed")
    try check(reader.length == AVAudioFramePosition(buffer.frameLength) * 2, "Incorrect file length")
    let decoded = AVAudioPCMBuffer(pcmFormat: reader.processingFormat, frameCapacity: buffer.frameLength * 2)!
    try reader.read(into: decoded)
    try check(decoded.frameLength == buffer.frameLength * 2, "Incorrect decoded length")
    for frame in 0..<Int(decoded.frameLength) {
      if format == .pcmFormatInt16 {
        try check(decoded.int16ChannelData?[0][frame] == 1234, "Int16 sample changed")
      } else {
        try check(decoded.floatChannelData?[0][frame] == 0.25, "Float32 sample changed")
      }
    }
  }

  private static func makeBuffer(
    format: AVAudioCommonFormat, sampleRate: Double, interleaved: Bool
  ) throws -> AVAudioPCMBuffer {
    let audioFormat = AVAudioFormat(commonFormat: format, sampleRate: sampleRate, channels: 1, interleaved: interleaved)!
    let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: 32)!
    buffer.frameLength = 32
    for frame in 0..<Int(buffer.frameLength) {
      if format == .pcmFormatInt16 {
        buffer.int16ChannelData?[0][frame] = 1234
      } else {
        buffer.floatChannelData?[0][frame] = 0.25
      }
    }
    return buffer
  }

  private static func temporaryAudioURL() -> URL {
    FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".caf")
  }
}
