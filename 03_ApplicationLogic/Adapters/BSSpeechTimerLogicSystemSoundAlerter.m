//
//  BSSpeechTimerLogicSystemSoundAlerter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <AudioToolbox/AudioToolbox.h>


#import "BSSpeechTimerLogicSystemSoundAlerter.h"

@interface BSSpeechTimerLogicSystemSoundAlerter()


@property (nonatomic,readonly) SystemSoundID markGreenSound;
@property (nonatomic,readonly) SystemSoundID markYellowSound;
@property (nonatomic,readonly) SystemSoundID markRedSound;
@property (nonatomic,readonly) SystemSoundID markBlinkSound;

@end


@implementation BSSpeechTimerLogicSystemSoundAlerter

-(instancetype) init
{
    if (self = [super init]) {
#if TARGET_OS_IPHONE
    NSNotificationCenter* defaultCenter = [NSNotificationCenter defaultCenter];
    [defaultCenter addObserver:self selector:@selector(didReceiveMemoryWarning:) name:UIApplicationDidReceiveMemoryWarningNotification object:nil];
#endif
    }
    return self;
}

-(void)dealloc
{
    [self cleanupSystemSounds];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


-(void) cleanupSystemSounds
{
    if (_markGreenSound) {
        AudioServicesDisposeSystemSoundID(_markGreenSound);
        _markGreenSound = 0;
    }
    if (_markYellowSound) {
        AudioServicesDisposeSystemSoundID(_markYellowSound);
        _markYellowSound = 0;
    }
    if (_markRedSound) {
        AudioServicesDisposeSystemSoundID(_markRedSound);
        _markRedSound = 0;
    }
    if (_markBlinkSound) {
        AudioServicesDisposeSystemSoundID(_markBlinkSound);
        _markBlinkSound = 0;
    }
}

#pragma mark - Notification Handlers


-(void) didReceiveMemoryWarning:(NSNotification*) notification
{
    [self cleanupSystemSounds];
}


#pragma mark - BSSpeechTimerLogicAlerter

- (void)playMarkGreenSound
{
    AudioServicesPlayAlertSound(self.markGreenSound);
}


- (void)playMarkYellowSound
{
    AudioServicesPlayAlertSound(self.markYellowSound);
}

- (void)playMarkRedSound
{
    AudioServicesPlayAlertSound(self.markRedSound);
}


- (void)playMarkBlinkSound
{
    AudioServicesPlayAlertSound(self.markBlinkSound);
}


#pragma mark - Internal Property Access

@synthesize markGreenSound = _markGreenSound;

-(SystemSoundID)markGreenSound
{
    if (!_markGreenSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"mark-green" withExtension:@"wav"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markGreenSound = snd;
        }
    }
    return _markGreenSound;
}

@synthesize markYellowSound = _markYellowSound;

-(SystemSoundID)markYellowSound
{
    if (!_markYellowSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"mark-yellow" withExtension:@"wav"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markYellowSound = snd;
        }
    }
    return _markYellowSound;
}

@synthesize markRedSound = _markRedSound;

-(SystemSoundID)markRedSound
{
    if (!_markRedSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"mark-red" withExtension:@"wav"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markRedSound = snd;
        }
    }
    return _markRedSound;
}


@synthesize markBlinkSound = _markBlinkSound;

-(SystemSoundID)markBlinkSound
{
    if (!_markBlinkSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"alarm" withExtension:@"aif"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markBlinkSound = snd;
        }
    }
    return _markBlinkSound;
}


@end
