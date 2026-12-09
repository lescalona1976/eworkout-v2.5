# Plugin propio de eAuction 2.0 (16-Nov-2026). La app usa Swift Package Manager (video_frame/Package.swift); este podspec
# queda solo por si alguna vez se vuelve a CocoaPods, con las mismas fuentes (como volume_keys).
Pod::Spec.new do |s|
  s.name             = 'video_frame'
  s.version          = '1.0.0'
  s.summary          = 'Un cuadro de un video para el dossier de eAuction 2.0'
  s.description      = 'Un cuadro de un video (el segundo 3) como imagen JPEG, sin reproducirlo.'
  s.homepage         = 'https://gelfensteinfarm.com'
  s.license          = { :type => 'Propietaria' }
  s.author           = { 'Gelfenstein Farm' => 'https://gelfensteinfarm.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'video_frame/Sources/video_frame/**/*.swift'
  s.dependency 'Flutter'
  s.frameworks       = 'AVFoundation'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
