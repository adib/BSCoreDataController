//
//  BSSpeechTimerLogicSystemSoundAlerter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimerLogic.h"

NS_ASSUME_NONNULL_BEGIN

/**
 An implementation of Speech Timer Logic's alerter through system sounds (AudioToolbox).
 */
@interface BSSpeechTimerLogicSystemSoundAlerter : NSObject<BSSpeechTimerLogicAlerter>

@end

NS_ASSUME_NONNULL_END
