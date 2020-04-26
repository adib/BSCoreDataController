//
//  BSSpeechTimeEntity.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef enum {
    BSSpeechTimeMarkNone,
    BSSpeechTimeMarkStarted,
    BSSpeechTimeMarkGreen,
    BSSpeechTimeMarkYellow,
    BSSpeechTimeMarkRed,
    BSSpeechTimeMarkBlink,
    // The "stop" time mark is primarily set to prevent the device from
    // running out of batteries due to a runaway timer since we keep the
    // device turned on while the timer is running.
    BSSpeechTimeMarkStop
} BSSpeechTimeMark;


typedef enum {
    BSSpeechTimerControlButtonStateNone,
    BSSpeechTimerControlButtonStateStart,
    BSSpeechTimerControlButtonStatePause,
    BSSpeechTimerControlButtonStateResume,
    BSSpeechTimerControlButtonStateStop,
    BSSpeechTimerControlButtonStateReset
} BSSpeechTimerControlButtonState;



@protocol BSSpeechTimeEntity<NSObject>

@end

NS_ASSUME_NONNULL_END
