import Foundation
import Testing

@testable import DropCore

// The wheel asks for encoders while a drag is over it, on the main thread. If the answer runs the
// run loop, the same question can arrive again before the first returns, and the app deadlocks.
@Suite(.serialized) struct EncoderProbeTests {
  @MainActor @Test(.enabled(if: ToolLocator.isAvailable(.ffmpeg)))
  func askingForEncodersNeverRunsTheRunLoop() {
    var reentered = 0
    for _ in 0..<20 {
      VideoOps.forgetEncoders()
      var ran = false
      RunLoop.main.perform { ran = true }
      _ = VideoOps.hasEncoder("h264_videotoolbox")
      if ran { reentered += 1 }
    }
    #expect(reentered == 0)
  }
}
