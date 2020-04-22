//
//  BSSpeechLogEntry.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimeEntity.h"

NS_ASSUME_NONNULL_BEGIN

@protocol BSSpeechLogEntry

@property (nonatomic, strong, nullable) NSDate* startTime;

@property (nonatomic, copy, nullable) NSSet<NSString*>* oratorEmailAddressSet;

@property (nonatomic, strong, nullable) NSString* oratorName;

@property (nonatomic, strong, nullable) NSString* speechTypeName;

-(NSTimeInterval) currentTime;

-(NSString*) currentTimeMarkLabel;

-(BSSpeechTimeMark) currentTimeMark;

-(NSTimeInterval) timeMarkGreenValue;

-(NSTimeInterval) timeMarkYellowValue;

-(NSTimeInterval) timeMarkRedValue;

-(NSTimeInterval) timeMarkBlinkValue;

-(NSTimeInterval) timeMarkStopValue;

@end

NS_ASSUME_NONNULL_END
