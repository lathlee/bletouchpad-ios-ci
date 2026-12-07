# BLETouchpad 最后一次构建

- 结果: **success**
- 提交: `2c6a626979be6d14d785a1f754e10dc60a9fb305`
- 时间: 2026-12-07 07:54:15 UTC

## 错误摘要
```
```
## 编译日志（末尾 2000 行）
```
Command line invocation:
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/xcodebuild build -project BLETouchpad.xcodeproj -scheme BLETouchpad -configuration Release -sdk iphoneos -derivedDataPath /Users/runner/work/_temp/dd CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY= CODE_SIGN_ENTITLEMENTS= ONLY_ACTIVE_ARCH=NO

Build settings from command line:
    CODE_SIGN_ENTITLEMENTS = 
    CODE_SIGN_IDENTITY = 
    CODE_SIGNING_ALLOWED = NO
    CODE_SIGNING_REQUIRED = NO
    ONLY_ACTIVE_ARCH = NO
    SDKROOT = iphoneos18.5

--- xcodebuild: WARNING: Using the first of multiple matching destinations:
{ platform:iOS, id:dvtdevice-DVTiPhonePlaceholder-iphoneos:placeholder, name:Any iOS Device }
{ platform:macOS, arch:arm64, variant:Designed for [iPad,iPhone], id:c41f764f34b2af9a666f83a2f79bf21c673ed4ac, name:My Mac }
{ platform:iOS Simulator, id:dvtdevice-DVTiOSDeviceSimulatorPlaceholder-iphonesimulator:placeholder, name:Any iOS Simulator Device }
note: Using codesigning identity override: 
ComputePackagePrebuildTargetDependencyGraph

Prepare packages

CreateBuildRequest

SendProjectDescription

CreateBuildOperation

ComputeTargetDependencyGraph
note: Building targets in dependency order
note: Target dependency graph (1 target)
    Target 'BLETouchpad' in project 'BLETouchpad' (no dependencies)

GatherProvisioningInputs

CreateBuildDescription

ExecuteExternalTool /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/actool --print-asset-tag-combinations --output-format xml1 /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets

ExecuteExternalTool /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang -v -E -dM -isysroot /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk -x c -c /dev/null

ExecuteExternalTool /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/actool --version --output-format xml1

ExecuteExternalTool /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc --version

ExecuteExternalTool /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/ld -version_details

Build description signature: 503d4411d1047f5b192df8a0b293e926
Build description path: /Users/runner/work/_temp/dd/Build/Intermediates.noindex/XCBuildData/503d4411d1047f5b192df8a0b293e926.xcbuilddata
ClangStatCache /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang-stat-cache /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk /Users/runner/work/_temp/dd/SDKStatCaches.noindex/iphoneos18.5-22F76-a529daf784b3616c7c04a36aeb7f5c05.sdkstatcache
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad.xcodeproj
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang-stat-cache /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk -o /Users/runner/work/_temp/dd/SDKStatCaches.noindex/iphoneos18.5-22F76-a529daf784b3616c7c04a36aeb7f5c05.sdkstatcache

CreateBuildDirectory /Users/runner/work/_temp/dd/Build/Products
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad.xcodeproj
    builtin-create-build-directory /Users/runner/work/_temp/dd/Build/Products

CreateBuildDirectory /Users/runner/work/_temp/dd/Build/Intermediates.noindex
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad.xcodeproj
    builtin-create-build-directory /Users/runner/work/_temp/dd/Build/Intermediates.noindex

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad-9b780ccefdcdf4f78a0cdf4104de2579-VFS-iphoneos/all-product-headers.yaml
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad.xcodeproj
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad-9b780ccefdcdf4f78a0cdf4104de2579-VFS-iphoneos/all-product-headers.yaml

CreateBuildDirectory /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad.xcodeproj
    builtin-create-build-directory /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos

CreateBuildDirectory /Users/runner/work/_temp/dd/Build/Intermediates.noindex/EagerLinkingTBDs/Release-iphoneos
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad.xcodeproj
    builtin-create-build-directory /Users/runner/work/_temp/dd/Build/Intermediates.noindex/EagerLinkingTBDs/Release-iphoneos

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_const_extract_protocols.json (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_const_extract_protocols.json

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftFileList (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftFileList

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftConstValuesFileList (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftConstValuesFileList

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.LinkFileList (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.LinkFileList

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-OutputFileMap.json (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-OutputFileMap.json

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.hmap (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.hmap

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyStaticMetadataFileList (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyStaticMetadataFileList

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyMetadataFileList (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyMetadataFileList

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-project-headers.hmap (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-project-headers.hmap

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-own-target-headers.hmap (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-own-target-headers.hmap

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-generated-files.hmap (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-generated-files.hmap

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-target-headers.hmap (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-target-headers.hmap

WriteAuxiliaryFile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-non-framework-target-headers.hmap (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    write-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-non-framework-target-headers.hmap

MkDir /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /bin/mkdir -p /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app

MkDir /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /bin/mkdir -p /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned

MkDir /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/unthinned (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /bin/mkdir -p /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/unthinned

GenerateAssetSymbols /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/actool /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets --compile /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app --output-format human-readable-text --notices --warnings --export-dependency-info /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_dependencies --output-partial-info-plist /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist --app-icon AppIcon --compress-pngs --enable-on-demand-resources YES --development-region en --target-device iphone --target-device ipad --minimum-deployment-target 16.0 --platform iphoneos --bundle-identifier com.example.bletouchpad --generate-swift-asset-symbol-extensions NO --generate-swift-asset-symbols /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols.swift --generate-objc-asset-symbols /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols.h --generate-asset-symbol-index /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols-Index.plist
/* com.apple.actool.document.warnings */
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets:./AppIcon.appiconset/(null)[2d][A_clean_flat_app_icon_for_an_i_2026-12-03T07-08-39.png]: warning: The app icon set "AppIcon" has an unassigned child.
/* com.apple.actool.compilation-results */
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols-Index.plist
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols.h
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols.swift


CompileAssetCatalogVariant thinned /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/actool /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets --compile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned --output-format human-readable-text --notices --warnings --export-dependency-info /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_dependencies_thinned --output-partial-info-plist /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist_thinned --app-icon AppIcon --compress-pngs --enable-on-demand-resources YES --development-region en --target-device iphone --target-device ipad --minimum-deployment-target 16.0 --platform iphoneos
/* com.apple.actool.document.warnings */
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets:./AppIcon.appiconset/(null)[2d][A_clean_flat_app_icon_for_an_i_2026-12-03T07-08-39.png]: warning: The app icon set "AppIcon" has an unassigned child.
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets:./AppIcon.appiconset/(null)[2d][A_clean_flat_app_icon_for_an_i_2026-12-03T07-08-39.png]: warning: The app icon set "AppIcon" has an unassigned child.
/* com.apple.actool.compilation-results */
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist_thinned
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned/AppIcon60x60@2x.png
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned/AppIcon76x76@2x~ipad.png
/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned/Assets.car


SwiftDriver BLETouchpad normal arm64 com.apple.xcode.tools.swift.compiler (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-SwiftDriver -- /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc -module-name BLETouchpad -O -whole-module-optimization -enforce-exclusivity\=checked @/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftFileList -enable-bare-slash-regex -enable-experimental-feature DebugDescriptionMacro -sdk /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk -target arm64-apple-ios16.0 -g -module-cache-path /Users/runner/work/_temp/dd/ModuleCache.noindex -Xfrontend -serialize-debugging-options -swift-version 5 -I /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -F /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -c -num-threads 3 -Xcc -ivfsstatcache -Xcc /Users/runner/work/_temp/dd/SDKStatCaches.noindex/iphoneos18.5-22F76-a529daf784b3616c7c04a36aeb7f5c05.sdkstatcache -output-file-map /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-OutputFileMap.json -use-frontend-parseable-output -save-temps -no-color-diagnostics -serialize-diagnostics -emit-dependencies -emit-module -emit-module-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftmodule -validate-clang-modules-once -clang-build-session-file /Users/runner/work/_temp/dd/ModuleCache.noindex/Session.modulevalidation -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/swift-overrides.hmap -emit-const-values -Xfrontend -const-gather-protocols-file -Xfrontend /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_const_extract_protocols.json -Xcc -iquote -Xcc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-generated-files.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-own-target-headers.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-target-headers.hmap -Xcc -iquote -Xcc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-project-headers.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/include -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources-normal/arm64 -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/arm64 -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources -emit-objc-header -emit-objc-header-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-Swift.h -working-directory /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci -no-emit-module-separately-wmo

SwiftCompile normal arm64 Compiling\ AppDelegate.swift,\ BLEManager.swift,\ ViewController.swift,\ GeneratedAssetSymbols.swift /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/AppDelegate.swift /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/BLEManager.swift /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/ViewController.swift /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/GeneratedAssetSymbols.swift (in target 'BLETouchpad' from project 'BLETouchpad')

CompileSwift normal arm64 (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/ViewController.swift:496:9: warning: switch must be exhaustive
        switch gr.state {
        ^
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/ViewController.swift:496:9: note: add missing case: '.possible'
        switch gr.state {
        ^
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/ViewController.swift:703:9: warning: switch must be exhaustive
        switch gr.state {
        ^
/Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/ViewController.swift:703:9: note: add missing case: '.possible'
        switch gr.state {
        ^

SwiftDriver\ Compilation BLETouchpad normal arm64 com.apple.xcode.tools.swift.compiler (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-Swift-Compilation -- /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc -module-name BLETouchpad -O -whole-module-optimization -enforce-exclusivity\=checked @/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftFileList -enable-bare-slash-regex -enable-experimental-feature DebugDescriptionMacro -sdk /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk -target arm64-apple-ios16.0 -g -module-cache-path /Users/runner/work/_temp/dd/ModuleCache.noindex -Xfrontend -serialize-debugging-options -swift-version 5 -I /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -F /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -c -num-threads 3 -Xcc -ivfsstatcache -Xcc /Users/runner/work/_temp/dd/SDKStatCaches.noindex/iphoneos18.5-22F76-a529daf784b3616c7c04a36aeb7f5c05.sdkstatcache -output-file-map /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-OutputFileMap.json -use-frontend-parseable-output -save-temps -no-color-diagnostics -serialize-diagnostics -emit-dependencies -emit-module -emit-module-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftmodule -validate-clang-modules-once -clang-build-session-file /Users/runner/work/_temp/dd/ModuleCache.noindex/Session.modulevalidation -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/swift-overrides.hmap -emit-const-values -Xfrontend -const-gather-protocols-file -Xfrontend /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_const_extract_protocols.json -Xcc -iquote -Xcc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-generated-files.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-own-target-headers.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-target-headers.hmap -Xcc -iquote -Xcc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-project-headers.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/include -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources-normal/arm64 -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/arm64 -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources -emit-objc-header -emit-objc-header-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-Swift.h -working-directory /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci -no-emit-module-separately-wmo

SwiftDriverJobDiscovery normal arm64 Compiling AppDelegate.swift, BLEManager.swift, ViewController.swift, GeneratedAssetSymbols.swift (in target 'BLETouchpad' from project 'BLETouchpad')

SwiftDriver\ Compilation\ Requirements BLETouchpad normal arm64 com.apple.xcode.tools.swift.compiler (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-Swift-Compilation-Requirements -- /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc -module-name BLETouchpad -O -whole-module-optimization -enforce-exclusivity\=checked @/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftFileList -enable-bare-slash-regex -enable-experimental-feature DebugDescriptionMacro -sdk /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk -target arm64-apple-ios16.0 -g -module-cache-path /Users/runner/work/_temp/dd/ModuleCache.noindex -Xfrontend -serialize-debugging-options -swift-version 5 -I /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -F /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -c -num-threads 3 -Xcc -ivfsstatcache -Xcc /Users/runner/work/_temp/dd/SDKStatCaches.noindex/iphoneos18.5-22F76-a529daf784b3616c7c04a36aeb7f5c05.sdkstatcache -output-file-map /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-OutputFileMap.json -use-frontend-parseable-output -save-temps -no-color-diagnostics -serialize-diagnostics -emit-dependencies -emit-module -emit-module-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftmodule -validate-clang-modules-once -clang-build-session-file /Users/runner/work/_temp/dd/ModuleCache.noindex/Session.modulevalidation -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/swift-overrides.hmap -emit-const-values -Xfrontend -const-gather-protocols-file -Xfrontend /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_const_extract_protocols.json -Xcc -iquote -Xcc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-generated-files.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-own-target-headers.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-all-target-headers.hmap -Xcc -iquote -Xcc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad-project-headers.hmap -Xcc -I/Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/include -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources-normal/arm64 -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/arm64 -Xcc -I/Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources -emit-objc-header -emit-objc-header-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-Swift.h -working-directory /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci -no-emit-module-separately-wmo

SwiftMergeGeneratedHeaders /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/BLETouchpad-Swift.h /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-Swift.h (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-swiftHeaderTool -arch arm64 /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad-Swift.h -o /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/DerivedSources/BLETouchpad-Swift.h

Copy /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/arm64-apple-ios.swiftmodule /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftmodule (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftmodule /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/arm64-apple-ios.swiftmodule

Copy /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/arm64-apple-ios.swiftdoc /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftdoc (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftdoc /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/arm64-apple-ios.swiftdoc

Copy /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/arm64-apple-ios.abi.json /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.abi.json (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.abi.json /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/arm64-apple-ios.abi.json

Copy /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/Project/arm64-apple-ios.swiftsourceinfo /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftsourceinfo (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftsourceinfo /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.swiftmodule/Project/arm64-apple-ios.swiftsourceinfo

Ld /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/BLETouchpad normal (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang -Xlinker -reproducible -target arm64-apple-ios16.0 -isysroot /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk -Os -L/Users/runner/work/_temp/dd/Build/Intermediates.noindex/EagerLinkingTBDs/Release-iphoneos -L/Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -F/Users/runner/work/_temp/dd/Build/Intermediates.noindex/EagerLinkingTBDs/Release-iphoneos -F/Users/runner/work/_temp/dd/Build/Products/Release-iphoneos -filelist /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.LinkFileList -Xlinker -rpath -Xlinker @executable_path/Frameworks -dead_strip -Xlinker -object_path_lto -Xlinker /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_lto.o -Xlinker -dependency_info -Xlinker /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_dependency_info.dat -fobjc-link-runtime -L/Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/iphoneos -L/usr/lib/swift -Xlinker -add_ast_path -Xlinker /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.swiftmodule -o /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/BLETouchpad

LinkAssetCatalog /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Sources/Assets.xcassets (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-linkAssetCatalog --thinned /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/thinned --thinned-dependencies /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_dependencies_thinned --thinned-info-plist-content /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist_thinned --unthinned /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_output/unthinned --unthinned-dependencies /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_dependencies_unthinned --unthinned-info-plist-content /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist_unthinned --output /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app --plist-output /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist
note: Emplaced /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Assets.car (in target 'BLETouchpad' from project 'BLETouchpad')
note: Emplaced /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/AppIcon60x60@2x.png (in target 'BLETouchpad' from project 'BLETouchpad')
note: Emplaced /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/AppIcon76x76@2x~ipad.png (in target 'BLETouchpad' from project 'BLETouchpad')

ProcessInfoPlistFile /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Info.plist /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Info.plist (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-infoPlistUtility /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci/BLETouchpad/Info.plist -producttype com.apple.product-type.application -genpkginfo /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/PkgInfo -expandbuildsettings -format binary -platform iphoneos -additionalcontentfile /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/assetcatalog_generated_info.plist -requiredArchitecture arm64 -o /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Info.plist

ExtractAppIntentsMetadata (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsmetadataprocessor --toolchain-dir /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain --module-name BLETouchpad --sdk-root /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS18.5.sdk --xcode-version 16F6 --platform-family iOS --deployment-target 16.0 --bundle-identifier com.example.bletouchpad --output /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app --target-triple arm64-apple-ios16.0 --binary-file /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/BLETouchpad --dependency-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad_dependency_info.dat --stringsdata-file /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/ExtractedAppShortcutsMetadata.stringsdata --source-file-list /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftFileList --metadata-file-list /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyMetadataFileList --static-metadata-file-list /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyStaticMetadataFileList --swift-const-vals-list /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/Objects-normal/arm64/BLETouchpad.SwiftConstValuesFileList --compile-time-extraction --deployment-aware-processing --validate-assistant-intents --no-app-shortcuts-localization
2026-12-07 07:54:14.566 appintentsmetadataprocessor[2969:12689] Starting appintentsmetadataprocessor export
2026-12-07 07:54:14.572 appintentsmetadataprocessor[2969:12689] warning: Metadata extraction skipped. No AppIntents.framework dependency found.

CopySwiftLibs /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-swiftStdLibTool --copy --verbose --scan-executable /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/BLETouchpad --scan-folder /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Frameworks --scan-folder /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/PlugIns --scan-folder /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/SystemExtensions --scan-folder /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Extensions --platform iphoneos --toolchain /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain --destination /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Frameworks --strip-bitcode --strip-bitcode-tool /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/bitcode_strip --emit-dependency-info /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/SwiftStdLibToolInputDependencies.dep --filter-for-swift-os
Ignoring --strip-bitcode because --sign was not passed

GenerateDSYMFile /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app.dSYM /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/BLETouchpad (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/dsymutil /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/BLETouchpad -o /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app.dSYM

AppIntentsSSUTraining (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsnltrainingprocessor --infoplist-path /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Info.plist --temp-dir-path /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/ssu --bundle-id com.example.bletouchpad --product-path /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app --extracted-metadata-path /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app/Metadata.appintents --metadata-file-list /Users/runner/work/_temp/dd/Build/Intermediates.noindex/BLETouchpad.build/Release-iphoneos/BLETouchpad.build/BLETouchpad.DependencyMetadataFileList --archive-ssu-assets
2026-12-07 07:54:14.616 appintentsnltrainingprocessor[2974:12697] Parsing options for appintentsnltrainingprocessor
2026-12-07 07:54:14.617 appintentsnltrainingprocessor[2974:12697] No AppShortcuts found - Skipping.

RegisterExecutionPolicyException /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-RegisterExecutionPolicyException /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app

Validate /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    builtin-validationUtility /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app -infoplist-subpath Info.plist
warning: All interface orientations must be supported unless the app requires full screen. (in target 'BLETouchpad' from project 'BLETouchpad')

Touch /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app (in target 'BLETouchpad' from project 'BLETouchpad')
    cd /Users/runner/work/bletouchpad-ios-ci/bletouchpad-ios-ci
    /usr/bin/touch -c /Users/runner/work/_temp/dd/Build/Products/Release-iphoneos/BLETouchpad.app

note: Disabling previews because SWIFT_VERSION is set and SWIFT_OPTIMIZATION_LEVEL=-O, expected -Onone (in target 'BLETouchpad' from project 'BLETouchpad')
** BUILD SUCCEEDED **

```
