//
//  BSSpeechTimerAccelerometerManager.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 30-12-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//
#import <CoreMotion/CoreMotion.h>

#import "FoundationAdditions.h"
#import "BSSpeechTimerMotionHandler.h"
#import "BSUserInterfaceDefaults.h"

NSString* const BSSpeechTimerMotionDeviceUprightStatusChanged = @"BSSpeechTimerMotionDeviceUprightStatusChanged";
NSString* const BSSpeechTimerMotionDeviceIsUprightKey = @"BSSpeechTimerMotionDeviceIsUprightKey";

@interface BSSpeechTimerMotionHandler ()

@end

@implementation BSSpeechTimerMotionHandler {
    CMMotionManager* _motionManager;
    BOOL _deviceIsUpright;
}

-(id)init
{
    if (self = [super init]) {
        
        _motionManager = [CMMotionManager new];
        // TODO: move these to UI defaults
        _motionManager.accelerometerUpdateInterval = [[BSUserInterfaceDefaults defaultInstance][@"accelerometerUpdateInterval"] doubleValue];
        
        // TODO: check user defaults before starting motion manager
        [self startAccelerometerUpdates];
    }
    return self;
}


-(void) startAccelerometerUpdates
{
    static NSOperationQueue* accelerationQueue;
    static float deviceUprightTresholdRatio;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        accelerationQueue = [NSOperationQueue new];
        accelerationQueue.maxConcurrentOperationCount = 1;
        deviceUprightTresholdRatio = [[BSUserInterfaceDefaults defaultInstance][@"deviceUprightTresholdRatio"] floatValue];
    });
    
    [_motionManager startAccelerometerUpdatesToQueue:accelerationQueue withHandler:^(CMAccelerometerData *accelerometerData, NSError *error) {
        void(^changeUprightStatus)(BOOL) = ^(BOOL uprightStatus) {
            NSDictionary* userInfo = @{BSSpeechTimerMotionDeviceIsUprightKey: @(uprightStatus)};
            NSNotification* notification = [NSNotification notificationWithName:BSSpeechTimerMotionDeviceUprightStatusChanged object:self userInfo:userInfo];
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                [[NSNotificationCenter defaultCenter] postNotification:notification];
            }];
            _deviceIsUpright = uprightStatus;
        };
        if (fabs(accelerometerData.acceleration.y) > deviceUprightTresholdRatio) {
            if (!_deviceIsUpright) {
                // device was not upright - post notification
                changeUprightStatus(YES);
            }
        } else {
            if (_deviceIsUpright) {
                // device was upright - post notification
                changeUprightStatus(NO);
            }
        }
    }];
}


@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerMotionHandler)