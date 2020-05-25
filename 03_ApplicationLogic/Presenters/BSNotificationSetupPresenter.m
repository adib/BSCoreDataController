//
//  BSNotificationSetupPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <AppKit/AppKit.h>
#endif

#import <UserNotifications/UserNotifications.h>
#import "BSNotificationSetupPresenter.h"
#import "SpeechTimerConstants.h"

@implementation BSNotificationSetupPresenter


-(void)configureOutput
{
    [self.output setNotificationInfoText:NSLocalizedString(@"Please enable notifications so that Speech Timer can notify you when it is time to alert the speaker when the application is running in the background.", @"Notification Info Label")];
    [self.output setNavigationTitle:NSLocalizedString(@"Notification Setup", @"Onboarding notification setup - navigation title")];
    [self updateNotificationEnabled:NO];
}

-(void) updateNotificationEnabled:(BOOL) enabled
{
    if (enabled) {
        [self.output setEnableNotificationButtonText:NSLocalizedString(@"Notifications Enabled",@"Enable Notification Button") enabled:NO];
    } else {
        [self.output setEnableNotificationButtonText:NSLocalizedString(@"Enable Notifications", @"Enable Notification Button") enabled:YES];
    }
}

// MARK: - Command Handlers

-(void) commandEnableNotification;
{
    if (@available(iOS 10.0, macOS 10.14, *)) {
        [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:UNAuthorizationOptionSound | UNAlertStyleBanner completionHandler:^(BOOL granted, NSError * _Nullable error) {
            DDLogDebug(@"Authorization granted: %d error: %@", granted,error);
            dispatch_async(dispatch_get_main_queue(), ^{
                [self updateNotificationEnabled:granted];
            });
        }];
    } else {
#if TARGET_OS_IPHONE
        // TODO: test this on iOS 9 devices
        UIUserNotificationSettings* notificationSettings = [UIUserNotificationSettings settingsForTypes:UIUserNotificationTypeAlert|UIUserNotificationTypeSound categories:nil];
        UIApplication* app = [UIApplication sharedApplication];
        [app registerUserNotificationSettings:notificationSettings];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UIUserNotificationType enabledTypes = app.currentUserNotificationSettings.types;
            BOOL notificationEnabled = (enabledTypes & UIUserNotificationTypeBadge) != 0;
            [self updateNotificationEnabled:notificationEnabled];
        });
#else
        // TODO: register notification for macOS prior to 10.14
#endif
    }
}

-(void) commandOnboardingCompleted;
{
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    // TODO: set preference when done
    //[defaults setBool:YES forKey:BSSpeechTimerPrefKeyOnboardingCompleted];
    [self.output dismiss];
}

@end
