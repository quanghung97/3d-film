Pod::Spec.new do |s|
  s.name = 'astara_tiktok_ads'
  s.version = '0.1.0'
  s.summary = 'Bridge for TikTok App Events in Astara.'
  s.homepage = 'https://geniport.com/'
  s.author = 'GENIPORT'
  s.source = { :path => '.' }
  s.source_files = 'Classes/**/*.{h,m}'
  s.ios.deployment_target = '15.0'
  s.dependency 'Flutter'
  s.dependency 'TikTokBusinessSDK', '1.7.2'
end
