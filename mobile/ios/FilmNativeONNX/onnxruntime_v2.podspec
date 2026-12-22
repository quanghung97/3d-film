Pod::Spec.new do |s|
  s.name = 'onnxruntime_v2'
  s.version = '0.0.1'
  s.summary = 'Native ONNX Runtime C ABI for the Film voice FFI client'
  s.homepage = 'https://github.com/microsoft/onnxruntime'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.author = 'Microsoft'
  # Microsoft.ML.OnnxRuntime 1.23.0 contains the official iOS XCFramework,
  # including the arm64/x86_64 simulator slice and iOS 15.1 deployment target.
  # The package hash was verified against the official NuGet catalog's SHA512.
  s.source = {
    :http => 'https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/1.23.0/microsoft.ml.onnxruntime.1.23.0.nupkg',
    :type => :zip,
    :flatten => false,
    :sha256 => 'cadbf21358de4b6002eddce08329465071271d52bb1483779f6f09670af281fc'
  }
  s.platform = :ios, '15.1'
  s.dependency 'Flutter'
  s.prepare_command = 'unzip -q -o runtimes/ios/native/onnxruntime.xcframework.zip'
  s.vendored_frameworks = 'onnxruntime.xcframework'
  s.static_framework = true
  s.libraries = 'c++'
  s.weak_frameworks = 'CoreML'
  s.preserve_paths = 'LICENSE'
  # No Objective-C wrapper is involved. Keep the two entry points used by
  # Dart's DynamicLibrary.process even when linking a static XCFramework.
  s.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '$(inherited) -Wl,-u,_OrtGetApiBase -Wl,-u,_OrtSessionOptionsAppendExecutionProvider_CPU -Wl,-export_dynamic'
  }
end
