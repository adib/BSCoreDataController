//
//  BSSpeechTimerUserNotificationHandler.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/7/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <AppCenter/AppCenter.h>
#import <AppCenterAnalytics/AppCenterAnalytics.h>
#import <AppCenterCrashes/AppCenterCrashes.h>


#import "BSSpeechTimerUserNotificationHandler.h"

#import "SpeechTimerConstants.h"

@implementation BSSpeechTimerUserNotificationHandler

// MARK: - UNUserNotificationCenterDelegate

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
didReceiveNotificationResponse:(UNNotificationResponse *)response
         withCompletionHandler:(void (^)(void))completionHandler API_AVAILABLE(macos(10.14)) API_AVAILABLE(macos(10.14));
{
    NSString* const notificationRequestIdentifier = response.notification.request.identifier;
    if([BSUserNotificationIdentifierRetentionMessage isEqual:notificationRequestIdentifier]) {
        // retention message
        [MSACAnalytics trackEvent:BSAnalyticsBeaconRetentionMessageLaunch];
    }
}

@end
