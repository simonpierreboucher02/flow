#!/usr/bin/env swift

import AppKit
import Foundation

// Load SVG
let svgPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "logo.svg"
let svgURL = URL(fileURLWithPath: svgPath)

guard let svgData = try? Data(contentsOf: svgURL),
      let svgImage = NSImage(data: svgData) else {
    print("Error: Cannot load SVG from \(svgPath)")
    exit(1)
}

// Icon sizes needed for .iconset
let sizes: [(name: String, size: Int)] = [
    ("icon_16x16", 16),
    ("icon_16x16@2x", 32),
    ("icon_32x32", 32),
    ("icon_32x32@2x", 64),
    ("icon_128x128", 128),
    ("icon_128x128@2x", 256),
    ("icon_256x256", 256),
    ("icon_256x256@2x", 512),
    ("icon_512x512", 512),
    ("icon_512x512@2x", 1024),
]

// Create iconset directory
let iconsetPath = "FlowBoard.iconset"
let fm = FileManager.default

try? fm.removeItem(atPath: iconsetPath)
try! fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

for entry in sizes {
    let size = NSSize(width: entry.size, height: entry.size)
    let image = NSImage(size: size)

    image.lockFocus()
    NSGraphicsContext.current?.imageInterpolation = .high
    svgImage.draw(in: NSRect(origin: .zero, size: size),
                  from: NSRect(origin: .zero, size: svgImage.size),
                  operation: .copy,
                  fraction: 1.0)
    image.unlockFocus()

    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else {
        print("Error: Cannot create PNG for \(entry.name)")
        continue
    }

    let outputPath = "\(iconsetPath)/\(entry.name).png"
    try! pngData.write(to: URL(fileURLWithPath: outputPath))
    print("Created \(entry.name).png (\(entry.size)x\(entry.size))")
}

print("\nIconset created at \(iconsetPath)")
print("Run: iconutil -c icns \(iconsetPath)")
