//
//  SpeechTimerConstants.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-08-13.
//
//

#import "SpeechTimerConstants.h"
#import "FoundationAdditions.h"

//NSString* const BSSpeechTimerCommonUbiquityContainerIdentifier = @"F3VP86DSRS.com.arcle.iphone.speechtimer.free";
NSString* const BSSpeechTimerCommonUbiquityContainerIdentifier = @"F3VP86DSRS.com.basilsalad.SpeechTimer";

NSString* const BSSpeechTimerShouldSaveNotification = @"BSSpeechTimerShouldSaveNotification";
NSString* const BSSpeechTimerDataAvailableNotification = @"BSSpeechTimerDocumentAvailableNotification";

NSString* const BSSpeechTimerPrefKeyTimeMarkAlert = @"timeMarkSound";
//NSString* const BSSpeechTimerPrefKeyAlertBlinkSound = @"BSSpeechTimerPrefKeyAlertBlinkSound";
NSString* const BSSpeechTimerPrefKeyAlertLiftToFlag = @"liftToFlag";

NSString* const BSSpeechTimerPrefKeyOnboardingCompleted = @"onboardingCompleted";


NSString* const BSSpeechTimerRetentionMessageKey = @"BSSpeechTimerRetentionMessageKey";

NSString* const BSSpeechTimerPrefKeyScreenshotMode = @"useScreenshotPreloadData";



// BEGIN: Pinch Media Beacon Names


NSString* const BSAnalyticsBeaconExport = @"Export Speech History";
NSString* const BSAnalyticsBeaconOpenSupportWebsite =	@"Open Application Support Website";
NSString* const BSAnalyticsBeaconOpenProductWebsite =	@"Open Application Product Website";
NSString* const BSAnalyticsBeaconCreateReferralMail = @"Create Application Referral e-mail";
NSString* const BSAnalyticsBeaconDisplayAboutView = 	@"Displaying About View";

/*
NSString* const BSAnalyticsBeaconOpenFullVersionAppStore @"Open Full Version App Store Page"

#define PINCH_ANALYTICS_BEACON_APPSTORE_FULL_VERSION_IN_HISTORY @"Open Full Version App Store Page (In History view)"

#define PINCH_ANALYTICS_BEACON_APPSTORE_FULL_VERSION_IN_SPEECH_TYPES @"Open Full Version App Store Page (In Speech types)"
*/

NSString* const BSAnalyticsBeaconDisplayMobileStore = @"Displaying Mobile Store";
NSString* const BSAnalyticsBeaconDisplayTips = @"Displaying Tips Site";
NSString* const BSAnalyticsBeaconSpeechTimingSession = @"Speech Timing Session";
NSString* const BSAnalyticsBeaconClearSpeechHistory = @"Clear Speech History";

NSString* const BSAnalyticsBeaconInAppPurchaseAttempt = @"Purchase selection from in-app store";

NSString* const BSAnalyticsBeaconRetentionMessageLaunch = @"Launch from Retention Message";

NSString* const BSAnalyticsBeaconDataOpenFailOnLaunch = @"Data Open Failure on Launch";

// the following beacons are not yet implemented


NSString* const BSAnalyticsBeaconSpeechTypeListEditMode = @"Speech Type List Editing";
NSString* const BSAnalyticsBeaconSpeechTypeCreate = @"Speech Type Create New";
NSString* const BSAnalyticsBeaconSpeechTypeEdit = @"Speech Type Edit Existing";
NSString* const BSAnalyticsBeaconSpeechTypeDelete =	@"Speech Type Delete Existing";

NSString* const BSAnalyticsParameterFeatureValidated = @"Feature validated";
NSString* const BSAnalyticsParameterSpeechTypeEditMode = @"Edit Mode";
NSString* const BSAnalyticsParameterProductIDKey = @"Product ID";

NSString* const BSAnalyticsParameterTimeLightEnabled = @"Time-a-light enabled";


NSString* const BSUserNotificationIdentifierRetentionMessage = @"com.basilsalad.speechtimer.retention";

// TODO: update this URL to Speech Timer Free and change for the mac version
#if TARGET_OS_IPHONE
NSString* const BSAppStoreURLString = @"https://itunes.apple.com/app/speech-timer-hd/id303623657?at=10lvzo&ct=AppLink";
#else
NSString* const BSAppStoreURLString = @"https://itunes.apple.com/app/speech-timer/id806734648?at=10lvzo&ct=AppLink";

#endif // TARGET_OS_IPHONE

// ---
// these product ID strings must correspond to the in-app purchase items in iTunes Connect
#if TARGET_OS_IPHONE
NSString* const BSSpeechTimerInAppCustomSpeechTypesProductID = @"com.basilsalad.speechtimer.inapp.speech.types.ios";
NSString* const BSSpeechTimerInAppCustomSpeechTypesPromotionProductID = @"com.basilsalad.speechtimer.inapp.speech.types.ios.promo";
#else
NSString* const BSSpeechTimerInAppCustomSpeechTypesProductID = @"com.basilsalad.speechtimer.inapp.speech.types.osx";
NSString* const BSSpeechTimerInAppCustomSpeechTypesPromotionProductID = @"com.basilsalad.speechtimer.inapp.speech.types.osx.promo";

#endif

NSString* BSSpeechTimerFullAppName(void)
{
#if !TARGET_OS_IPHONE
    NSString* systemName = @"macOS";
#else
    NSString* systemName = [[UIDevice currentDevice] systemName];
#endif
    return [NSString localizedStringWithFormat:NSLocalizedString(@"Speech Timer for %@", @"App Full Name"), systemName];
}

NSString* BSAppTipsURLString(void)
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        str = BSTrackingURLString(@"http://basilsalad.com/ios/speech-timer/users-guide/", @"tips");
    });
    return str;
}

NSString* BSMobileStoreURLString(void)
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        str = BSTrackingURLString(@"http://basilsalad.com/mobile/", @"more applications");
    });
    return str;
}

NSString* BSAppMailReferralURLString(void)
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
#if TARGET_OS_IPHONE
        str = BSTrackingURLString(@"http://basilsalad.com/ios/speech-timer/", @"history report");
#else
        str = BSTrackingURLString(@"http://basilsalad.com/os-x/speech-timer/", @"history report");
#endif
    });
    return str;
}

#if !TARGET_OS_IPHONE
#endif // !TARGET_OS_IPHONE




