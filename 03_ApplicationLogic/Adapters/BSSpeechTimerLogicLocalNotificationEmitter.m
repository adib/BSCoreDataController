//
//  BSSpeechTimerLogicLocalNotificationEmitter.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 25/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerLogicLocalNotificationEmitter.h"

@interface BSSpeechTimerLogicLocalNotificationEmitter ()

@end


@implementation BSSpeechTimerLogicLocalNotificationEmitter

-(instancetype) init
{
    if(self = [super init]) {
        _userNotificationCenter = [UNUserNotificationCenter currentNotificationCenter];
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

#pragma mark - BSSpeechTimerLogicUserNotificationEmitter


- (void)presentUserNotificationForTimeMark:(BSSpeechTimeMark)mark ofSpeechTypeName:(nonnull NSString *)speechTypeName
{
    // https://www.hackingwithswift.com/read/21/2/scheduling-notifications-unusernotificationcenter-and-unnotificationrequest
    
    if (@available(iOS 10.0, macOS 10.14, *)) {
        /// TODO: main implementation on NSUSerNotificationRequest
    } else {
#if TARGET_OS_IPHONE
        // TODO: test this on iOS 9 devices
#else
        // TODO: register notification for macOS prior to 10.14
#endif
    }
}

-(void) removePendingNotifications
{
    if (@available(iOS 10.0, macOS 10.14, *)) {
        /// TODO: main implementation on NSUSerNotificationRequest
    } else {
#if TARGET_OS_IPHONE
        // TODO: test this on iOS 9 devices
#else
        // TODO: register notification for macOS prior to 10.14
#endif
    }

}

@end
