//
//  BSSpeechLogEntry.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimeEntity.h"

typedef enum  {
    BSSpeechTimerStateStopped,
    BSSpeechTimerStateRunning,
    BSSpeechTimerStatePaused
} BSSpeechTimerState;

@protocol BSSpeechTypeEntity;

NS_ASSUME_NONNULL_BEGIN

@protocol BSSpeechLogEntry

@property (nonatomic, strong, nullable) NSDate* startTime;

@property (nonatomic, copy, nullable) NSSet<NSString*>* oratorEmailAddressSet;

@property (nonatomic, strong, nullable) NSString* oratorName;

@property (nonatomic, strong, nullable) NSString* speechTypeName;

-(NSTimeInterval) currentTime;

-(BSSpeechTimeMark) currentTimeMark;

-(NSTimeInterval) timeMarkGreenValue;

-(NSTimeInterval) timeMarkYellowValue;

-(NSTimeInterval) timeMarkRedValue;

-(NSTimeInterval) timeMarkBlinkValue;

-(NSTimeInterval) timeMarkStopValue;

@property (nonatomic,readonly) BSSpeechTimerState timerState;

@property (nonatomic, strong) id oratorEmailAddresses;

@property (nonatomic, strong) NSNumber* completed;

-(void) startTimer;

-(void) pauseTimer;

-(void) resetTimer;

-(void) updateTimeMarkFromSpeechType:(id<BSSpeechTypeEntity>) speechType;


-(NSDate* _Nullable) nextGreenTime;
-(NSDate* _Nullable) nextYellowTime;
-(NSDate* _Nullable) nextRedTime;
-(NSDate* _Nullable) nextBlinkTime;
-(NSDate* _Nullable) nextStopTime;

-(NSTimeInterval) timeMark:(BSSpeechTimeMark)mark;


@end

NS_ASSUME_NONNULL_END
