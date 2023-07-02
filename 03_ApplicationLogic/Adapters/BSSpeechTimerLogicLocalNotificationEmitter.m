//
//  BSSpeechTimerLogicLocalNotificationEmitter.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 25/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <UserNotifications/UserNotifications.h>

#import "BSSpeechTimerLogicLocalNotificationEmitter.h"

@interface BSSpeechTimerLogicLocalNotificationEmitter ()

@end

NSString* const BSSpeechTimeFlagLocalNotificationKey = @"BSSpeechTimeFlagLocalNotificationKey";

@implementation BSSpeechTimerLogicLocalNotificationEmitter

-(instancetype) init
{
    if(self = [super init]) {
        if (@available(iOS 10.0, macOS 10.14, *)) {
            _userNotificationCenter = [UNUserNotificationCenter currentNotificationCenter];
        } else {
            // Fallback on earlier versions
#if !TARGET_OS_IPHONE
            _oldUserNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
#endif
        }
    }
    return self;
}


-(void)dealloc
{

    if (@available(iOS 10.0, macOS 10.14, *)) {
        ///...
    } else {
#if TARGET_OS_IPHONE
        // TODO: test this on iOS 9 devices
#else
        // TODO: register notification for macOS prior to 10.14
#endif
    }
}

-(void) _scheduleLocalNotificationOn:(NSDate*) fireDate
{
    
}

#pragma mark - BSSpeechTimerLogicUserNotificationEmitter


-(void) presentNotificationAt:(NSDate*) fireDate title:(NSString*) notificationTitle body:(NSString*) notificationBody targetContentIdentifier:(NSString* _Nullable) contentIdentifier notificationIdentifierReceiver:(void(^)(NSString* _Nullable)) receiver
{
    NSString* const notificationSoundFile = @"pop.aif";
    // https://www.hackingwithswift.com/read/21/2/scheduling-notifications-unusernotificationcenter-and-unnotificationrequest
    
    NSString* const notificationIdentifier = [NSString stringWithFormat:@"com.basilsalad.speechtimer.notification.time-mark.%d", (int)round([fireDate timeIntervalSinceReferenceDate])];

    if (@available(iOS 10.0, macOS 10.14, *)) {
        NSProcessInfo* processInfo = [NSProcessInfo processInfo];
        id<NSObject> notificationRequestActivity = [processInfo beginActivityWithOptions:NSActivityBackground reason:[NSString stringWithFormat:@"Scheduling Notification at %@", fireDate]];

        UNUserNotificationCenter* notificationCenter = self.userNotificationCenter;
        UNMutableNotificationContent* notificationContent = [UNMutableNotificationContent new];
        notificationContent.title = notificationTitle;
        notificationContent.body = notificationBody;
        notificationContent.sound = [UNNotificationSound soundNamed:notificationSoundFile];
        if (@available(iOS 13.0, *)) {
            notificationContent.targetContentIdentifier = contentIdentifier;
        } else {
            // Fallback on earlier versions
        }
        
        if(@available(ios 15.0, macos 12.0, tvOS 15.0, watchOS 8.0, *)) {
            notificationContent.interruptionLevel = UNNotificationInterruptionLevelTimeSensitive;
        }

        NSDate* now = [NSDate date];
        NSTimeInterval fireTime = [fireDate timeIntervalSinceDate:now];
        UNTimeIntervalNotificationTrigger* notificationTrigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:fireTime repeats:NO];
        UNNotificationRequest* notificationRequest = [UNNotificationRequest requestWithIdentifier:notificationIdentifier content:notificationContent trigger:notificationTrigger];
        [notificationCenter addNotificationRequest:notificationRequest withCompletionHandler:^(NSError * _Nullable notificationError) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (notificationError) {
                    DDLogError(@"Could not schedule notification at %@ error: %@", fireDate, notificationError);
                    receiver(nil);
                } else {
                    receiver(notificationIdentifier);
                }
                [processInfo endActivity:notificationRequestActivity];
            });
        }];

    } else {
#if !TARGET_OS_IPHONE
        // Alternative path for macOS 10.13
        NSUserNotificationCenter* userNotificationCenter = self.oldUserNotificationCenter;
        NSUserNotification* alarm = [NSUserNotification new];
        alarm.soundName = notificationSoundFile;
        alarm.deliveryDate = fireDate;
        alarm.title = notificationTitle;
        alarm.subtitle = notificationBody;
        alarm.userInfo = @{BSSpeechTimeFlagLocalNotificationKey: notificationIdentifier};
        [userNotificationCenter scheduleNotification:alarm];
#else
        DDLogWarn(@"OS version not supported for notification");
        receiver(nil);
#endif
    }
}

-(BOOL) removePendingNotificationWithIdentifiers:(NSSet<NSString *> *)notificationIdentifiers
{
    if (@available(iOS 10.0, macOS 10.14, *)) {
        [self.userNotificationCenter removePendingNotificationRequestsWithIdentifiers:[notificationIdentifiers allObjects]];
        return YES;
    } else {
        DDLogWarn(@"OS version not supported for notification");

#if !TARGET_OS_IPHONE
        // macOS 10.13
        NSUserNotificationCenter* userNotificationCenter = self.oldUserNotificationCenter;
        NSMutableArray* scheduledNotifications = [userNotificationCenter.scheduledNotifications mutableCopy];
        NSMutableIndexSet* toBeRemoved = [NSMutableIndexSet new];
        [scheduledNotifications enumerateObjectsUsingBlock:^(NSUserNotification*  notification, NSUInteger idx, BOOL *stop) {
            NSString* scheduledIdentifier = notification.userInfo[BSSpeechTimeFlagLocalNotificationKey];
            if(scheduledIdentifier && [notificationIdentifiers containsObject:scheduledIdentifier]) {
                [toBeRemoved addIndex:idx];
            }
        }];
        if([toBeRemoved count] > 0) {
            [scheduledNotifications removeObjectsAtIndexes:toBeRemoved];
            userNotificationCenter.scheduledNotifications = scheduledNotifications;
            return YES;
        } else {
            return NO;
        }
#else
        return NO;
#endif
    }
}



@end
