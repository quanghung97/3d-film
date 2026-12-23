import AVFoundation

enum SpeechAudioFileError: Error {
  case incompatibleFormat
}

func appendSpeechAudioBuffer(
  _ buffer: AVAudioPCMBuffer, to file: inout AVAudioFile?, at url: URL
) throws {
  if file == nil {
    file = try AVAudioFile(
      forWriting: url,
      settings: buffer.format.settings,
      commonFormat: buffer.format.commonFormat,
      interleaved: buffer.format.isInterleaved
    )
  }
  // CoreAudio can trap instead of throwing when a buffer's format differs.
  guard let output = file, output.processingFormat == buffer.format else {
    throw SpeechAudioFileError.incompatibleFormat
  }
  try output.write(from: buffer)
}
