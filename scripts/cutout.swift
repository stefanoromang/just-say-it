// Just Say It – Stefano Roman Gunness · MIT License
// Developer-only: lifts the subject (notebook, pen, microphone) off its background with Apple's on-device Vision.
// Usage: swift scripts/cutout.swift input.png output.png
import CoreImage
import Foundation
import Vision

let input = URL(fileURLWithPath: CommandLine.arguments[1]), output = URL(fileURLWithPath: CommandLine.arguments[2])
let handler = VNImageRequestHandler(url: input)
let request = VNGenerateForegroundInstanceMaskRequest()
try handler.perform([request])
guard let subject = request.results?.first else { FileHandle.standardError.write(Data("No subject found\n".utf8)); exit(1) }
let cut = try subject.generateMaskedImage(ofInstances: subject.allInstances, from: handler, croppedToInstancesExtent: false)
try CIContext().writePNGRepresentation(of: CIImage(cvPixelBuffer: cut), to: output, format: .RGBA8,
                                       colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
