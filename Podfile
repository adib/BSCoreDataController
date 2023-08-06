# Uncomment this line to define a global platform for your project
# platform :ios, "6.0"
source 'https://github.com/CocoaPods/Specs.git'

abstract_target 'All' do
	use_frameworks!

	pod 'CocoaLumberjack', '3.8.0'
	pod 'AppCenter', '5.0.2'

	pod 'MGTemplateEngine', :git => 'https://github.com/adib/MGTemplateEngine.git'

	target "SpeechTimerHD" do
		platform :ios, "11.0"
		pod 'OpenSSL-Universal',  '1.1.2100'
	end


	target "SpeechTimerHDbeta" do
		platform :ios, "11.0"
		pod 'OpenSSL-Universal',  '1.1.2100'

	end

	target "SpeechTimer" do
		platform :osx, "10.13"
		pod 'OpenSSL-Universal',  '1.1.2100'

	end

	target "SpeechTimerScaffold" do
		platform :osx, "10.13"
		pod 'OpenSSL-Universal',  '1.1.2100'

	end

	target "SpeechTimerBeta" do
		platform :osx, "10.13"
		pod 'OpenSSL-Universal',  '1.1.2100'

	end
end

target 'CommonLogicTests' do
  inherit! :search_paths
  use_frameworks!
  platform :ios, "12.0"
  pod 'OCMockito', '~> 7.0.1'
end


