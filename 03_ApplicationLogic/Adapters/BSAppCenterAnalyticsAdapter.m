//
//  BSAppCenterAnalyticsAdapter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

// temporarily disable App Center for ARM64
#if ! (DEBUG && TARGET_CPU_ARM64)
#import <AppCenterAnalytics/AppCenterAnalytics.h>
#endif

#import "BSAppCenterAnalyticsAdapter.h"

#import "SpeechTimerConstants.h"

NSString* BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey = @"phase";

@implementation BSAppCenterAnalyticsAdapter


-(void)recordRetentionMessageLaunch
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconRetentionMessageLaunch
             withProperties:@{
             }];
#endif
}

-(void)recordDataOpenFailOnLaunch
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconDataOpenFailOnLaunch
             withProperties:@{
             }];
#endif
}
// MARK: - BSSpeechTimerLogicAnalytics

- (void)recordStartTiming
{
    DDLogDebug(@"Start Timing");
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-start"
             }];
#endif
}

- (void)recordStopTiming
{
    DDLogDebug(@"Stop Timing");
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-end"
             }];
#endif
}

// MARK: - BSSpeechHistoryLogicAnalytics

-(void) recordClearSpeechHistory;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconClearSpeechHistory];
#endif
}

-(void) recordGenerateReport;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconExport];
#endif
}

// MARK: - BSSettingsLogicAnalytics


-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID
             }];
#endif
}

-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID validated:(BOOL) validated;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID,
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}

-(void) recordDisplayTips;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconDisplayTips];
#endif
}

-(void) recordDisplayMobileStore;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconDisplayMobileStore];
#endif
}

// MARK: - BSSpeechConfigLogicAnalytics

-(void) recordSpeechTypeToggleEditMode:(BOOL) editing featureValid:(BOOL) validated;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeListEditMode
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false",
                 BSAnalyticsParameterSpeechTypeEditMode: editing ? @"true" : @"false"
             }];
#endif
}


-(void) recordSpeechTypeEditCompletedWithFeatureValid:(BOOL) validated;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeEdit
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}


-(void) recordSpeechTypeDeleteCompletedWithFeatureValid:(BOOL) validated;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeDelete
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}


-(void) recordSpeechTypeCreateWithFeatureValid:(BOOL) validated;
{
#if ! (DEBUG && TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeCreate
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}


@end
