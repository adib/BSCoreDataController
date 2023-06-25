//
//  BSSpeechTimerLogicTestAlerter.h
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimerLogic.h"


NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerLogicTestAlerter : NSObject<BSSpeechTimerLogicAlerter>


@property (nonatomic, readonly) int greenSoundPlayCount;
@property (nonatomic, readonly) int yellowSoundPlayCount;
@property (nonatomic, readonly) int redSoundPlayCount;

@property (nonatomic, readonly) int blinkSoundPlayCount;


@end

NS_ASSUME_NONNULL_END
