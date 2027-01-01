// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "camber_desktop",
  platforms: [.macOS(.v10_15)],
  products: [.library(name: "camber-desktop", targets: ["camber_desktop"])],
  targets: [.target(name: "camber_desktop")]
)
