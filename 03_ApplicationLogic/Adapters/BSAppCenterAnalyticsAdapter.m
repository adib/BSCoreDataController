//
//  BSAppCenterAnalyticsAdapter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//


#import <AppCenterAnalytics/AppCenterAnalytics.h>

#import "BSAppCenterAnalyticsAdapter.h"

@implementation BSAppCenterAnalyticsAdapter

// MARK: - BSSpeechTimerLogicAnalytics

- (void)recordStartTiming
{
    // TODO: call App Center
 //
    DDLogDebug(@"Start Timing");
}

- (void)recordStopTiming
{
    // TODO: call App Center
   // <#code#>
    DDLogDebug(@"Stop Timing");

}

@end
