
# Unreleased

## Fixed

 - Crash on Ad Banner View - [3871960979u](https://appcenter.ms/users/support-d5ot/apps/Speech-Timer-for-iOS/crashes/errors/3871960979u/overview)

## Changed

 - Improve support for larger accessibility sizes in Speech Timer Controls
    - TODO: accessibility size for button size in iPhone
 
 
# 2023-08-09 - Release 2.5 iOS

## Added

 - Unit tests for BSSpeechTimerLogic.
 - Protocol implementations for BSSpeechTimerLogic.
 
 
## Changed

 - Update to AppCenter 5.0.2
 - Update to CocoaLumberjack 3.8.0
 - Moved MGTemplateEngine to our own fork of the library,
 - Update deployment targets to iOS 11.0 and macOS 10.13 so that it compiles under Xcode 14.3
 - Since Xcode 14.3, the minimum iOS version is iOS 11 (also iPadOS 11).
 - Refactor local notifications and remove notification support below iOS 11.
 - User permissions dialog (iOS) now asks for both Notifications and Contacts permissions.
 - Moved away from deprecated iOS local notification handler for retention message.
 - The minimum macOS version is now 10.13.
 
 ## Fixed
 
  - Error while restoring transactions due to window scene issues.
  
  
 
 

# Removed

 - Obsolete Submodules
    - `Externals/MGTemplateEngine`
    - `Externals/ILTranslucentView`
 - References to the deprecated iAd framework.


# 2021-07-25 Speech Timer for macOS 2.6.2

## Changed

 - macOS Timer Logic – keep updating even when lost focus, due to multi-monitor situation
    - keep device awake even in background.
    - increase update frequency in background
    
    
# 2020-11-14 Speech Timer for macOS 2.6

## Changed

 - Corner radius of Timer Display window and its timer lights now matches Big Sur's larger window border radius, when run in it.
 - Optimized Timer Display  window resizing speed – don't redraw during live-resize to make the UI more responsive.
 - Application icon now matches Big Sur's style.
 - Updated to App Center 4.0.0 which adds ARM64 support.
 
 
## Fixed

 - Color signaling in Timer Display window. Apperently Big Sur doesn't support custom `CIFilter` subclasses any longer, which caused it to break.


# 2020-11-10 Speech Timer for macOS 2.5

## Changed

 - Apple Silicon support.
 - Moved OpenSSL to use XCFrameworks.


# 2020-11-9 Spech Timer for iOS 2.4.2

## Fixed

 - (iPadOS) Fix crash while clearing speech history -  [3499668227u](https://appcenter.ms/users/support-d5ot/apps/Speech-Timer-for-iOS/crashes/errors/3499668227u/overview).
 
 
# 2020-07-18 - Speech Timer for macOS 2.4


## Added

- Menu bar item "Enter Presentation Screen" and related shortcut key.

## Changed

- Updated crash reporting library to App Center 3.3.1
- Renamed "Full Screen in Largest Screen" to "Enter Presentation Screen" because it would move the window to the iPad Mini since the system reports it to have the largest physical size.


## Fixed

 - Orator Name not updated in timer display
 - Calling UI not on main thread during speech history export
 - Mis-aligned orator name and speech type on timer display

# 2020-05-28 - Speech Timer for iOS 2.4

 
## Changed

- Start move to [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
    - Refactor Speech History Report into the  _Business Logic_ layer.
- Time Mark Notifications
    - Use `UNUserNotificationCenter` in systems that use it.
    - Show speech type and orator name in notification body (even for older notification systems).
- Updated UI Restoration to use  `NSUserActivity`-based restoration.
    - TODO: restoration support for iOS 12 and earlier.
- Time Signal Display
    - iOS use `BSTimeIntervalView` for time light displays to make it consistent with the macOS app
    - Use monospaced digit as time interval font.
 - Crash Reporting moved from CrashLytics to App Center  (iOS and macOS)
 - Analytics moved from Flurry to App Center (iOS)
 - Tab Bar icons updated to comply with iOS HIG of 25pt*25pt
 - Added button insets
 - Flag button on iPad
    - Location is now on the leftmost of control buttons (to prevent accidental pushes)
    - On portrait mode, the button is to the left of the speech types button.
 - Buttons uses the Title 1 font instead of Headline font.
 
 
 ## Removed
 
 - Restoration of modal dialogs – too hard to do for now.


 ## Added
 
 - Support for multiple windows and scenes.
    - Notification would show the correct scene
 - Launch Image for iPhone

## Known Issues

- Launch Storyboard for iPad is blank. There is no way to differentiate layout constraints between portrait and landscape in iPad since both has the same set of size classes.
  
# 2019-10-06 – Speech Timer for iOS 2.3

## Added
 - Dark mode on iOS
 - Ensure even row speech type heights on iOS
 - Support large text side on iOS 13 and later.
 
#  2019-08-25 Speech Timer for iOS 2.2.3

## Changed

 - Select Speech Type - now uses modal form sheet on iPad.
 - Orator name text field is now minimum of 36 points to be more touch friendly.
 - Orator name text field is placed on top of the view controller on iPad so that the on-screen keyboard doesn't obscure it.
- Make Speech History List modal on iPad
- Make Speech Type List modal on iPad
- Don't refresh receipts on startup (iOS)

## Removed
 - Disabled Core Data on iCloud for iOS 11 and later
 - Support for Time-a-Light

# 2019-07-17 Speech Timer for macOS 2.3

 - Updated to CocoaLumberjack 3.5.3
 - Updated to Fabric 1.10.1
 - Updated to Crashlytics 3.13.1
 - Use dynamic system colors for green/yellow/red lights for macOS when running on Mojave or later
    - Timer Display
    - Timer Controls
    - Touch Bar
    - Speech History
- Disabled Core Data on iCloud on macOS 10.13 and later
    


