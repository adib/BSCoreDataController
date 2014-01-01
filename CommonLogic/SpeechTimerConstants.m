//
//  SpeechTimerConstants.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-08-13.
//
//

#import "SpeechTimerConstants.h"

NSString* const BSSpeechTimerShouldSaveNotification = @"BSSpeechTimerShouldSaveNotification";
NSString* const BSSpeechTimerDataAvailableNotification = @"BSSpeechTimerDocumentAvailableNotification";

NSString* const BSSpeechTimerPrefKeyTimeMarkAlert = @"timeMarkSound";
//NSString* const BSSpeechTimerPrefKeyAlertBlinkSound = @"BSSpeechTimerPrefKeyAlertBlinkSound";
NSString* const BSSpeechTimerPrefKeyAlertLiftToFlag = @"liftToFlag";

NSString* const BSAppBuildNumberRestorationKey  = @"BSAppBuildNumberRestorationKey";

NSString* const BSAppDisplayName = @"BSAppDisplayName";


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

// the following beacons are not yet implemented


NSString* const BSAnalyticsBeaconSpeechTypeListEditMode = @"Speech Type List Editing";
NSString* const BSAnalyticsBeaconSpeechTypeCreate = @"Speech Type Create New";
NSString* const BSAnalyticsBeaconSpeechTypeEdit = @"Speech Type Edit Existing";
NSString* const BSAnalyticsBeaconSpeechTypeDelete =	@"Speech Type Delete Existing";

NSString* const BSAnalyticsParameterFeatureValidated = @"Feature validated";
NSString* const BSAnalyticsParameterSpeechTypeEditMode = @"Edit Mode";
NSString* const BSAnalyticsParameterProductIDKey = @"Product ID";


// TODO: update this URL to Speech Timer Free
NSString* const BSAppStoreURLString = @"http://click.linksynergy.com/fs-bin/click?id=tsdvw3X10zg&subid=&offerid=146261.1&type=10&tmpid=3909&u1=SpeechTimerApp&RD_PARM1=http%3A%2F%2Fitunes.apple.com%2FWebObjects%2FMZStore.woa%2Fwa%2FviewSoftware%3Fid%3D299470308%2526mt%3D8";

// ---
// these product ID strings must correspond to the in-app purchase items in iTunes Connect
NSString* const BSSpeechTimerInAppCustomSpeechTypesProductID = @"com.basilsalad.speechtimer.inapp.speech.types";

NSString* BSFormatURLString(NSString* baseString, NSString* term)
{
    NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString* appNameEscaped=[infoDictionary[BSAppDisplayName] stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSString* termEscaped = [term stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSString* appVersionEscaped = [infoDictionary[@"CFBundleShortVersionString"] stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSString* url = [NSString stringWithFormat:@"%@?utm_campaign=Application&utm_source=%@&utm_medium=Application&utm_content=%@-%@&utm_term=%@",baseString,appNameEscaped,appNameEscaped,appVersionEscaped,termEscaped];
    return url;
}

NSString* BSAppTipsURLString()
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        str = BSFormatURLString(@"http://basilsalad.com/ios/speech-timer/tips/", @"tips");
    });
    return str;
}

NSString* BSMobileStoreURLString()
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        str = BSFormatURLString(@"http://basilsalad.com/mobile/", @"more applications");
    });
    return str;
}

NSString* BSAppMailReferralURLString()
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
#if TARGET_OS_IPHONE
        str = BSFormatURLString(@"http://basilsalad.com/ios/speech-timer/", @"history report");
#else
        str = BSFormatURLString(@"http://basilsalad.com/os-x/speech-timer/", @"history report");
#endif
    });
    return str;
}


