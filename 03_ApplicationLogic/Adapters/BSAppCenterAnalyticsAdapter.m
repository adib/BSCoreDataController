//
//  BSAppCenterAnalyticsAdapter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

// temporarily disable App Center for ARM64
#import <AppCenterAnalytics/AppCenterAnalytics.h>

#import "BSAppCenterAnalyticsAdapter.h"

#import "SpeechTimerConstants.h"

NSString* BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey = @"phase";

@implementation BSAppCenterAnalyticsAdapter


-(void)recordRetentionMessageLaunch
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconRetentionMessageLaunch
             withProperties:@{
             }];
}

-(void)recordDataOpenFailOnLaunch
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconDataOpenFailOnLaunch
             withProperties:@{
             }];
}
// MARK: - BSSpeechTimerLogicAnalytics

- (void)recordStartTiming
{
    DDLogDebug(@"Start Timing");
    [MSACAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-start"
             }];
}

- (void)recordStopTiming
{
    DDLogDebug(@"Stop Timing");
    [MSACAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-end"
             }];
}

// MARK: - BSSpeechHistoryLogicAnalytics

-(void) recordClearSpeechHistory;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconClearSpeechHistory];
}

-(void) recordGenerateReport;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconExport];
}

// MARK: - BSSettingsLogicAnalytics


-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID
             }];
}

-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID validated:(BOOL) validated;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID,
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}

-(void) recordDisplayTips;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconDisplayTips];
}

-(void) recordDisplayMobileStore;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconDisplayMobileStore];
}

// MARK: - BSSpeechConfigLogicAnalytics

-(void) recordSpeechTypeToggleEditMode:(BOOL) editing featureValid:(BOOL) validated;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeListEditMode
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false",
                 BSAnalyticsParameterSpeechTypeEditMode: editing ? @"true" : @"false"
             }];
}


-(void) recordSpeechTypeEditCompletedWithFeatureValid:(BOOL) validated;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeEdit
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}


-(void) recordSpeechTypeDeleteCompletedWithFeatureValid:(BOOL) validated;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeDelete
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}


-(void) recordSpeechTypeCreateWithFeatureValid:(BOOL) validated;
{
    [MSACAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeCreate
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}


@end
