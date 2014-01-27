//
//  SpeechTimerConstants.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-08-13.
//
//

#import "SpeechTimerConstants.h"
#import "FoundationAdditions.h"

NSString* const BSSpeechTimerShouldSaveNotification = @"BSSpeechTimerShouldSaveNotification";
NSString* const BSSpeechTimerDataAvailableNotification = @"BSSpeechTimerDocumentAvailableNotification";

NSString* const BSSpeechTimerPrefKeyTimeMarkAlert = @"timeMarkSound";
//NSString* const BSSpeechTimerPrefKeyAlertBlinkSound = @"BSSpeechTimerPrefKeyAlertBlinkSound";
NSString* const BSSpeechTimerPrefKeyAlertLiftToFlag = @"liftToFlag";

NSString* const BSAppBuildNumberRestorationKey  = @"BSAppBuildNumberRestorationKey";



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


// TODO: update this URL to Speech Timer Free and change for the mac version
NSString* const BSAppStoreURLString = @"http://click.linksynergy.com/fs-bin/click?id=tsdvw3X10zg&subid=&offerid=146261.1&type=10&tmpid=3909&u1=SpeechTimerApp&RD_PARM1=http%3A%2F%2Fitunes.apple.com%2FWebObjects%2FMZStore.woa%2Fwa%2FviewSoftware%3Fid%3D299470308%2526mt%3D8";

// ---
// these product ID strings must correspond to the in-app purchase items in iTunes Connect
#if TARGET_OS_IPHONE
NSString* const BSSpeechTimerInAppCustomSpeechTypesProductID = @"com.basilsalad.speechtimer.inapp.speech.types";
#else
NSString* const BSSpeechTimerInAppCustomSpeechTypesProductID = @"com.basilsalad.speechtimer.inapp.speech.types.mac";
#endif


NSString* BSAppTipsURLString()
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        str = BSTrackingURLString(@"http://basilsalad.com/ios/speech-timer/tips/", @"tips");
    });
    return str;
}

NSString* BSMobileStoreURLString()
{
    static NSString* str;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        str = BSTrackingURLString(@"http://basilsalad.com/mobile/", @"more applications");
    });
    return str;
}

NSString* BSAppMailReferralURLString()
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
@implementation BSWebTracker (SpeechTimerConstants)

+(instancetype)defaultInstance
{
    static BSWebTracker* instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [self new];
        // TODO: setup this subdomain
        instance.trackerURLString = [NSString stringWithFormat:@"%s://%s.%s","http","t","speechtimer.org"];
    });
    return instance;
}

@end
#endif // !TARGET_OS_IPHONE




