//
//  BSSpeechTimerLogicLocalNotificationEmitter.h
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 25/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@class UNUserNotificationCenter;
@class NSUserNotificationCenter;

#import "BSSpeechTimerLogic.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerLogicLocalNotificationEmitter : NSObject<BSSpeechTimerLogicNotificationEmitter>


@property (nonatomic, strong, nullable) UNUserNotificationCenter* userNotificationCenter API_AVAILABLE(macos(10.14));

#if !TARGET_OS_IPHONE
@property (nonatomic, strong, nullable) NSUserNotificationCenter* oldUserNotificationCenter;
#endif

@end

NS_ASSUME_NONNULL_END
