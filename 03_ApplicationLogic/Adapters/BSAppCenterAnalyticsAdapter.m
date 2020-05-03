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
@end
