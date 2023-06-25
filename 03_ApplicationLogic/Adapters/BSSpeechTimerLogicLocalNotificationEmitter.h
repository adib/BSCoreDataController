//
//  BSSpeechTimerLogicLocalNotificationEmitter.h
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 25/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>

#import "BSSpeechTimerLogic.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerLogicLocalNotificationEmitter : NSObject<BSSpeechTimerLogicNotificationEmitter>

@property (nonatomic, strong) UNUserNotificationCenter* userNotificationCenter;

@end

NS_ASSUME_NONNULL_END
