//
//  BSSpeechTimerLogicTestAlerter.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerLogicTestAlerter.h"


@implementation BSSpeechTimerLogicTestAlerter {
}

#pragma mark - BSSpeechTimerLogicAlerter;

- (void)playMarkGreenSound
{
    _greenSoundPlayCount++;
}

- (void)playMarkYellowSound
{
    _yellowSoundPlayCount++;
}

- (void)playMarkRedSound
{
    _redSoundPlayCount++;
}


- (void)playMarkBlinkSound
{
    _blinkSoundPlayCount++;
}
@end
