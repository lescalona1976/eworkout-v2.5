# Plugin propio de eAuction 2.0 (13-Nov-2026). La app usa Swift Package Manager (volume_keys/Package.swift); este podspec
# queda solo por si alguna vez se vuelve a CocoaPods, con las mismas fuentes.
Pod::Spec.new do |s|
  s.name             = 'volume_keys'
  s.version          = '1.0.0'
  s.summary          = 'Botones de volumen para el cronómetro de eAuction 2.0'
  s.description      = 'Botones de volumen para el cronómetro de eAuction 2.0, sin cambiar el volumen.'
  s.homepage         = 'https://gelfensteinfarm.com'
  s.license          = { :type => 'Propietaria' }
  s.author           = { 'Gelfenstein Farm' => 'https://gelfensteinfarm.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'volume_keys/Sources/volume_keys/**/*.swift'
  s.dependency 'Flutter'
  s.frameworks       = 'AVFoundation', 'MediaPlayer'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
