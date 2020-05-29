//
//  SpeechTimerConstants.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-08-13.
//
//

#import <Foundation/Foundation.h>

#if !TARGET_OS_IPHONE
#import "BSWebTracker.h"
#endif // !TARGET_OS_IPHONE

extern NSString* const BSSpeechTimerDataAvailableNotification;
extern NSString* const BSSpeechTimerPrefKeyTimeMarkAlert;
extern NSString* const BSSpeechTimerPrefKeyAlertBlinkSound;
extern NSString* const BSSpeechTimerPrefKeyAlertLiftToFlag;
extern NSString* const BSSpeechTimerPrefKeyOnboardingCompleted;

extern NSString* const BSSpeechTimerPrefKeyScreenshotMode;

NSString* BSAppTipsURLString(void);
NSString* BSMobileStoreURLString(void);
NSString* BSAppMailReferralURLString(void);

extern NSString* const BSAppStoreURLString;


extern NSString* const BSSpeechTimerInAppCustomSpeechTypesProductID;
extern NSString* const BSSpeechTimerInAppCustomSpeechTypesPromotionProductID;

extern NSString* const BSSpeechTimerShouldSaveNotification;

extern NSString* const BSSpeechTimerRetentionMessageKey;


// Analytics beacons

extern NSString* const BSAnalyticsBeaconExport;
extern NSString* const BSAnalyticsBeaconOpenSupportWebsite;
extern NSString* const BSAnalyticsBeaconOpenProductWebsite;
extern NSString* const BSAnalyticsBeaconCreateReferralMail;
extern NSString* const BSAnalyticsBeaconDisplayAboutView;
extern NSString* const BSAnalyticsBeaconDisplayMobileStore;
extern NSString* const BSAnalyticsBeaconDisplayTips;
extern NSString* const BSAnalyticsBeaconSpeechTimingSession;
extern NSString* const BSAnalyticsBeaconClearSpeechHistory;
extern NSString* const BSAnalyticsBeaconInAppPurchaseAttempt;

extern NSString* const BSAnalyticsBeaconRetentionMessageLaunch;

extern NSString* const BSAnalyticsBeaconDataOpenFailOnLaunch;

extern NSString* const BSAnalyticsBeaconSpeechTypeListEditMode;
extern NSString* const BSAnalyticsBeaconSpeechTypeCreate;
extern NSString* const BSAnalyticsBeaconSpeechTypeEdit;
extern NSString* const BSAnalyticsBeaconSpeechTypeDelete;

extern NSString* const BSAnalyticsParameterFeatureValidated;
extern NSString* const BSAnalyticsParameterSpeechTypeEditMode;
extern NSString* const BSAnalyticsParameterProductIDKey;

extern NSString* const BSAnalyticsParameterTimeLightEnabled;


#if !TARGET_OS_IPHONE

@interface BSWebTracker (SpeechTimerConstants)

+(instancetype) defaultInstance;
@end

#endif // !TARGET_OS_IPHONE

extern NSString* const BSSpeechTimerCommonUbiquityContainerIdentifier;
