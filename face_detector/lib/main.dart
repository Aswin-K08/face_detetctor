import 'package:face_detector/view/face_detector_view.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: FaceDetectorView(),
    );
  }
}     
/// - Define  external storage and camera permissions in `AndroidManifest.xml` file for Android. 
//  - Define camera and external storage permissions in iOS at both `podfile` and `info.plist` . 
//  - ⚠️Change compile SDK version and target SDK version that is suitable for Face detection. At the time of this documentation, it is 35. 
//  - For iOS target is 15.5 , XCode 15.3.0 and Swift 5.
//  - ML Kit does not support 32-bit architectures (i386 and armv7). ML Kit does support 64-bit architectures (x86_64 and arm64). Check this [list](https://developer.apple.com/support/required-device-capabilities/) to see if your device has the required device capabilities.
//  - Since ML Kit does not support 32-bit architectures (i386 and armv7), you need to exclude armv7 architectures in Xcode in order to run `flutter build ios` or `flutter build ipa`
//  - **For Android** 
// 	 - In `gradle.properties` file add
// 
// 	android.useAndroidX=true
// 	android.enableJetifier=true
// 	
//	- Add permissions to your `AndroidManifest.xml` file. There are `debug`, `main`, and `profile` versions which are chosen depending on how you start your app.
// 	- [Here](https://github.com/Baseflow/flutter-permission-handler/blob/master/permission_handler/example/android/app/src/main/AndroidManifest.xml)'s an example `AndroidManifest.xml` with a complete list of all possible permissions.
// - For iOS add
// 	- [Here](https://github.com/Baseflow/flutter-permission-handler/blob/master/permission_handler/example/ios/Runner/Info.plist)'s an example `Info.plist` with a complete list of all possible permissions.
// 	- Add necessary permissions only. Here we need to add  only camera and external storage. 
// 	- In PodFile
// 	- `'PERMISSION_CAMERA=1'` Add like this along with other permissions. It needs to be set to 1 if that permission is needed or else can be set to 0. 
// 	- In info.Plist
// 	- Add this `NSCameraUsageDescription` in key. 
// - After adding these request for permission with Permission.'permission_you_need'.request method. It will return a window for providing permissions. If already granted, it will not return anything. 
// - For some platforms, Permissions after denied needs to be manually enabled. For camera use `Permissions.camera` and for managing storage `Permissions.manageExternalStorage`(only for android, iOS doesn't need it) .
//Add for ios in info.plist for accessing application directory
// <key>NSPhotoLibraryUsageDescription</key>
// 	<string>This app needs access to photo library to save detected faces</string>
// 	<key>NSPhotoLibraryAddUsageDescription</key>
// 	<string>This app needs access to save photos of detected faces</string>
// 	<key>NSDocumentsFolderUsageDescription</key>
// 	<string>This app needs access to documents folder to save and view face images</string>
// 	<key>UIFileSharingEnabled</key>
// 	<true/>
// 	<key>LSSupportsOpeningDocumentsInPlace</key>
// 	<true/>