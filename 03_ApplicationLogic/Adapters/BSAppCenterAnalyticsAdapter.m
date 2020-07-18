//
//  BSAppCenterAnalyticsAdapter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//


#import <AppCenterAnalytics/AppCenterAnalytics.h>

#import "BSAppCenterAnalyticsAdapter.h"

#import "SpeechTimerConstants.h"

NSString* BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey = @"phase";

@implementation BSAppCenterAnalyticsAdapter


-(void)recordRetentionMessageLaunch
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconRetentionMessageLaunch
             withProperties:@{
             }];
}

-(void)recordDataOpenFailOnLaunch
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconDataOpenFailOnLaunch
             withProperties:@{
             }];
}
// MARK: - BSSpeechTimerLogicAnalytics

- (void)recordStartTiming
{
    DDLogDebug(@"Start Timing");
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-start"
             }];
}

- (void)recordStopTiming
{
    DDLogDebug(@"Stop Timing");
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTimingSession
             withProperties:@{
                 BSAnalyticsBeaconSpeechTimingSessionEventPhaseKey: @"timing-end"
             }];
}

// MARK: - BSSpeechHistoryLogicAnalytics

-(void) recordClearSpeechHistory;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconClearSpeechHistory];
}

-(void) recordGenerateReport;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconExport];
}

// MARK: - BSSettingsLogicAnalytics


-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID
             }];
}

-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID validated:(BOOL) validated;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconInAppPurchaseAttempt
             withProperties:@{
                 BSAnalyticsParameterProductIDKey: productID,
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}

-(void) recordDisplayTips;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconDisplayTips];
}

-(void) recordDisplayMobileStore;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconDisplayMobileStore];
}

// MARK: - BSSpeechConfigLogicAnalytics

-(void) recordSpeechTypeToggleEditMode:(BOOL) editing featureValid:(BOOL) validated;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeListEditMode
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false",
                 BSAnalyticsParameterSpeechTypeEditMode: editing ? @"true" : @"false"
             }];

}


-(void) recordSpeechTypeEditCompletedWithFeatureValid:(BOOL) validated;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeEdit
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];

}


-(void) recordSpeechTypeDeleteCompletedWithFeatureValid:(BOOL) validated;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeDelete
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}


-(void) recordSpeechTypeCreateWithFeatureValid:(BOOL) validated;
{
    [MSAnalytics trackEvent:BSAnalyticsBeaconSpeechTypeCreate
             withProperties:@{
                 BSAnalyticsParameterFeatureValidated: validated ? @"true" : @"false"
             }];
}


@end
