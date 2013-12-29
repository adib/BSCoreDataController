//
//  BSSpeechTimerAccelerometerManager.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 30-12-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SynthesizeSingleton.h"

@interface BSSpeechTimerMotionHandler : NSObject

@end

extern NSString* const BSSpeechTimerMotionDeviceUprightStatusChanged;
extern NSString* const BSSpeechTimerMotionDeviceIsUprightKey;

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerMotionHandler)
