Pod::Spec.new do |s|
  s.name = 'camber_desktop'
  s.version = '0.0.1'
  s.summary = 'Native window controls for Flutter on macOS.'
  s.homepage = 'https://pub.dev/packages/camber_desktop'
  s.license = { :file => '../LICENSE' }
  s.author = 'Camber'
  s.source = { :path => '.' }
  s.source_files = 'camber_desktop/Sources/**/*.swift'
  s.dependency 'FlutterMacOS'
  s.platform = :osx, '10.15'
  s.swift_version = '5.0'
end
