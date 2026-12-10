# Copia local para la 2.0 (13-Nov-2026). La app usa Swift Package Manager (ed_screen_recorder/Package.swift); este
# podspec queda solo por si alguna vez se vuelve a CocoaPods, con las mismas fuentes.
Pod::Spec.new do |s|
  s.name             = 'ed_screen_recorder'
  s.version          = '0.0.1'
  s.summary          = 'Flutter Screen Recorder'
  s.description      = 'Flutter Screen Recorder (ReplayKit)'
  s.homepage         = 'https://github.com/endmr11/ed_screen_recorder'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'ed_screen_recorder' => 'https://github.com/endmr11' }
  s.source           = { :path => '.' }
  s.source_files     = 'ed_screen_recorder/Sources/ed_screen_recorder/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
