//
//  BSAppCenterAnalyticsAdapter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

// temporarily disable App Center for ARM64
#if !TARGET_CPU_ARM64
#import <AppCenterAnalytics/AppCenterAnalytics.h>
#endif

#import "BSAppCenterAnalyticsAdapter.h"

#import "SpeechTimerConstants.h"

NSString* BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey = @"phase";

@implementation BSAppCenterAnalyticsAdapter


-(void)recordRetentionMessageLaunch
{
#if !TARGET_CPU_ARM64
    [MSAnalytics trackEvent:BSAnalyticsBeaconRetentionMessageLaunch
             withProperties:@{
             }];
#endif
}

-(void)recordDataOpenFailOnLaunch
{
#if !TARGET_CPU_ARM64
    [MSAnalytics trackEvent:BSAnalyticsBeaconDataOpenFailOnLaunch
             withProperties:@{
             }];
#endif
}
// MARK: - BSSpeechTimerLogicAnalytics

- (void)recordStartTiming
{
    DDLogDebug(@"Start Timing");
#if !TARGET_CPU_ARM64
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-start"
             }];
#endif
}

- (void)recordStopTiming
{
    DDLogDebug(@"Stop Timing");
#if !TARGET_CPU_ARM64
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-end"
             }];
#endif
}

// MARK: - BSSpeechHistoryLogicAnalytics

-(void) recordClearSpeechHistory;
{
#if !TARGET_CPU_ARM64
    [MSAnalytics trackEvent:BSAnalyticsBeaconClearSpeechHistory];
#endif
}

-(void) recordGenerateReport;
{
#if !TARGET_CPU_ARM64
    [MSAnalytics trackEvent:BSAnalyticsBeaconExport];
#endif
}

// MARK: - BSSettingsLogicAnalytics


-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID
             }];
#endif
}

-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID validated:(BOOL) validated;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID,
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}

-(void) recordDisplayTips;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconDisplayTips];
#endif
}

-(void) recordDisplayMobileStore;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconDisplayMobileStore];
#endif
}

// MARK: - BSSpeechConfigLogicAnalytics

-(void) recordSpeechTypeToggleEditMode:(BOOL) editing featureValid:(BOOL) validated;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeListEditMode
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false",
                 BSAnalyticsParameterSpeechTypeEditMode: editing ? @"true" : @"false"
             }];
#endif
}


-(void) recordSpeechTypeEditCompletedWithFeatureValid:(BOOL) validated;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeEdit
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}


-(void) recordSpeechTypeDeleteCompletedWithFeatureValid:(BOOL) validated;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeDelete
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}


-(void) recordSpeechTypeCreateWithFeatureValid:(BOOL) validated;
{
#if ! (TARGET_CPU_ARM64)
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeCreate
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
#endif
}


@end
