#import "BSSpeechTimerModel.h"
#import "FoundationAdditions.h"
#import "TimeUtilities.h"


@interface BSSpeechTimerModel ()

// Private interface goes here.

@end


@implementation BSSpeechTimerModel

-(void) notifyTimeMarkChanged
{
	NSNotification* notification = [NSNotification notificationWithName:BSSpeechTimerModelTimeMarkChangedNotification object:self];
	[[NSNotificationQueue defaultQueue] enqueueNotification:notification
											   postingStyle:NSPostWhenIdle
											   coalesceMask:NSNotificationCoalescingOnName|NSNotificationCoalescingOnSender
												   forModes:nil];
}


+(NSString*) timeLabelFromTimeInterval:(NSTimeInterval) timeInterval
{
	int hours,mins;
    float secs;
    NSString* separator = [NSLocale timeComponentSeparator];
	BSSplitTimeInterval(timeInterval, &hours, &mins, &secs);
	if (hours == 0) {
		return [NSString stringWithFormat:@"%02d%@%02d", mins,separator,(int)floor(secs)];
	} else {
		return [NSString stringWithFormat:@"%02d%@%02d%@%02d",hours,separator,mins,separator,(int)floor(secs)];
	}
}

+(NSDateFormatter*) shortDateFormatter
{
    static NSDateFormatter* fmt;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [NSDateFormatter new];
        fmt.dateStyle = NSDateFormatterShortStyle;
        fmt.timeStyle = NSDateFormatterNoStyle;
    });
    return fmt;
}

+(NSDateFormatter*) shortTimeFormatter
{
    static NSDateFormatter* fmt;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [NSDateFormatter new];
        fmt.dateStyle = NSDateFormatterNoStyle;
        fmt.timeStyle = NSDateFormatterShortStyle;
    });
    return fmt;
}
#pragma mark Interface Implementation


-(BOOL) setTimeMark:(BSSpeechTimeMark) mark atTime:(NSTimeInterval) time
{
	NSTimeInterval delta;
	BOOL success = NO;
	switch (mark) {
		case BSSpeechTimeMarkGreen:
			delta = time - self.timeMarkGreenValue;
			self.timeMarkGreenValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkYellow:
			delta = time - self.timeMarkYellowValue;
			self.timeMarkYellowValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkRed:
			delta = time - self.timeMarkRedValue;
			self.timeMarkRedValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkBlink:
			delta = time - self.timeMarkBlinkValue;
			self.timeMarkBlinkValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkStop:
			delta = time - self.timeMarkStopValue;
			self.timeMarkStopValue = time;
			success = YES;
			break;
		default:
			break;
	}
	if (success) {
        const NSTimeInterval redBlinkDelta = 5;
        const NSTimeInterval stopBlinkDelta = 5;
        if (delta > 0) {
            // increase in time
            if (self.timeMarkGreenValue > self.timeMarkYellowValue) {
                self.timeMarkYellow = self.timeMarkGreen;
            }
            if (self.timeMarkYellowValue > self.timeMarkRedValue) {
                self.timeMarkRed = self.timeMarkYellow;
            }
            if (self.timeMarkRedValue > self.timeMarkBlinkValue + redBlinkDelta) {
                self.timeMarkBlinkValue = self.timeMarkRedValue + redBlinkDelta;
            }
            if (self.timeMarkBlinkValue > self.timeMarkStopValue + stopBlinkDelta) {
                self.timeMarkStopValue = self.timeMarkBlinkValue + stopBlinkDelta;
            }
        } else if (delta < 0) {
            // decrease in time
            if (self.timeMarkStopValue < self.timeMarkBlinkValue) {
                self.timeMarkBlink = self.timeMarkStop;
            }
            if (self.timeMarkBlinkValue < self.timeMarkRedValue) {
                self.timeMarkRed = self.timeMarkBlink;
            }
            if (self.timeMarkRedValue < self.timeMarkYellowValue) {
                self.timeMarkYellow = self.timeMarkRed;
            }
            
            if (self.timeMarkYellowValue < self.timeMarkGreenValue) {
                self.timeMarkGreen = self.timeMarkYellow;
            }
        }

		if (self.timeMarkGreenValue < 0) {
			self.timeMarkGreenValue = 0;
		}
		if (self.timeMarkYellowValue < 0) {
			self.timeMarkYellowValue = 0;
		}
		if (self.timeMarkRedValue < 0) {
			self.timeMarkRedValue = 0;
		}
		if (self.timeMarkBlinkValue < 0) {
			self.timeMarkBlinkValue = 0;
		}
		if (self.timeMarkStopValue < 0) {
			self.timeMarkStopValue = 0;
		}
		
        
		[self notifyTimeMarkChanged];
	}
	return success;
}


-(NSTimeInterval) timeMark:(BSSpeechTimeMark)mark
{
	switch (mark) {
		case BSSpeechTimeMarkRed:
			return self.timeMarkRedValue;
			break;
		case BSSpeechTimeMarkGreen:
			return self.timeMarkGreenValue;
			break;
		case BSSpeechTimeMarkYellow:
			return self.timeMarkYellowValue;
			break;
		case BSSpeechTimeMarkBlink:
			return self.timeMarkBlinkValue;
			break;
		case BSSpeechTimeMarkStop:
			return self.timeMarkStopValue;
			break;
		default:
			return 0;
			break;
	}
}


// TODO: get a better name for this
-(void) setTimeMarkFromSpeechTimerModel:(BSSpeechTimerModel*) src
{
	if (src != nil) {
		self.speechTypeName = src.speechTypeName;
        
		self.timeMarkGreen = src.timeMarkGreen;
		self.timeMarkYellow = src.timeMarkYellow;
		self.timeMarkRed = src.timeMarkRed;
		self.timeMarkBlink = src.timeMarkBlink;
        // set to the bigger stop time so that the timer doesn't stop whie re-selecting time.
		self.timeMarkStopValue = MAX(self.timeMarkStopValue,src.timeMarkStopValue);        
	}
}


-(void) startTimer
{
	if (self.stopTime == nil && self.startTime != nil ) {
		// double start
        BSDebugLog(@"Double start");
		return;
	}
	
	if (self.stopTime != nil && self.startTime != nil) {
		self.accumulatorValue += [self.stopTime timeIntervalSinceDate:self.startTime];
	}
    self.startTime = [NSDate date];
    self.stopTime = nil;
}


-(void) pauseTimer
{
	if(self.stopTime != nil) {
		// double pause
		BSDebugLog(@"double pause.");
		return;
	}
	self.stopTime = [NSDate date];
}


-(void) resetTimer
{
    self.startTime = nil;
    self.stopTime = nil;
    self.accumulator = 0;
}



-(NSDate*) nextGreenTime
{
    NSTimeInterval elapsed = self.currentTime;
    if (self.timerState != BSSpeechTimerStateRunning) {
        return nil;
    }
    NSTimeInterval remaining = self.timeMarkGreenValue - elapsed;
    return remaining > 0 ? [NSDate dateWithTimeIntervalSinceNow:remaining] : nil;
}


-(NSDate*) nextYellowTime
{
    NSTimeInterval elapsed = self.currentTime;
    if (self.timerState != BSSpeechTimerStateRunning) {
        return nil;
    }
    NSTimeInterval remaining = self.timeMarkYellowValue - elapsed;
    return remaining > 0 ? [NSDate dateWithTimeIntervalSinceNow:remaining] : nil;
}


-(NSDate*) nextRedTime
{
    NSTimeInterval elapsed = self.currentTime;
    if (self.timerState != BSSpeechTimerStateRunning) {
        return nil;
    }
    NSTimeInterval remaining = self.timeMarkRedValue - elapsed;
    return remaining > 0 ? [NSDate dateWithTimeIntervalSinceNow:remaining] : nil;
}


-(NSDate*) nextBlinkTime
{
    NSTimeInterval elapsed = self.currentTime;
    if (self.timerState != BSSpeechTimerStateRunning) {
        return nil;
    }
    NSTimeInterval remaining = self.timeMarkBlinkValue - elapsed;
    return remaining > 0 ? [NSDate dateWithTimeIntervalSinceNow:remaining] : nil;
}


-(NSDate*) nextStopTime
{
    NSTimeInterval elapsed = self.currentTime;
    if (self.timerState != BSSpeechTimerStateRunning) {
        return nil;
    }
    NSTimeInterval remaining = self.timeMarkStopValue - elapsed;
    return remaining > 0 ? [NSDate dateWithTimeIntervalSinceNow:remaining] : nil;
}

#pragma mark Property Access


-(BSSpeechTimerState) timerState
{
	if (self.startTime != nil && self.stopTime == nil) {
		return BSSpeechTimerStateRunning;
	} else if (self.startTime != nil && self.stopTime != nil) {
		return BSSpeechTimerStatePaused;
	} else {
		return BSSpeechTimerStateStopped;
	}
}


-(BSSpeechTimeMark) currentTimeMark
{
	if (self.startTime != nil) {
		NSTimeInterval elapsed = self.currentTime;
		
		if (elapsed >= self.timeMarkStopValue) {
			return BSSpeechTimeMarkStop;
		} else if (elapsed >= self.timeMarkBlinkValue) {
			return BSSpeechTimeMarkBlink;
		} else if (elapsed >= self.timeMarkRedValue) {
			return BSSpeechTimeMarkRed;
		} else if (elapsed >= self.timeMarkYellowValue) {
			return BSSpeechTimeMarkYellow;
		} else if(elapsed >= self.timeMarkGreenValue) {
			return BSSpeechTimeMarkGreen;
		} else {
            return BSSpeechTimeMarkStarted;
        }
	}
	return BSSpeechTimeMarkNone;
}


-(NSTimeInterval) currentTime
{
	NSDate* endDate = self.stopTime != nil ? self.stopTime : [NSDate date];
	if (self.startTime != nil) {
		return [endDate timeIntervalSinceDate:self.startTime] + self.accumulatorValue;
	}
	return 0;
}

-(NSString *)currentTimeLabel
{
    return [[self class] timeLabelFromTimeInterval:self.currentTime];
}

-(NSString *)timeMarkGreenLabel
{
    return [[self class] timeLabelFromTimeInterval:self.timeMarkGreenValue];
}


-(NSString *)timeMarkYellowLabel
{
    return [[self class] timeLabelFromTimeInterval:self.timeMarkYellowValue];
}


-(NSString *)timeMarkRedLabel
{
    return [[self class] timeLabelFromTimeInterval:self.timeMarkRedValue];
}

-(NSString *)timeMarkBlinkLabel
{
    return [[self class] timeLabelFromTimeInterval:self.timeMarkBlinkValue];
}

-(NSString *)timeMarkStopLabel
{
    return [[self class] timeLabelFromTimeInterval:self.timeMarkStopValue];
}

+(NSSet *)keyPathsForValuesAffectingTimeMarkGreenLabel
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkGreen, nil];
    });
    return set;
}

+(NSSet *)keyPathsForValuesAffectingTimeMarkYellowLabel
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkYellow, nil];
    });
    return set;
}

+(NSSet *)keyPathsForValuesAffectingTimeMarkRedLabel
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkRed, nil];
    });
    return set;
}

+(NSSet *)keyPathsForValuesAffectingTimeMarkBlinkLabel
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkBlink, nil];
    });
    return set;
}

+(NSSet *)keyPathsForValuesAffectingTimeMarkStopLabel
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkStop, nil];
    });
    return set;
}


-(NSString *)currentTimeMarkLabel
{
    // TODO: return time mark label
    switch ([self currentTimeMark]) {
        case BSSpeechTimeMarkNone:
        case BSSpeechTimeMarkStarted:
            return NSLocalizedString(@"Undertimed",@"Time Mark");
        case BSSpeechTimeMarkGreen:
            return NSLocalizedString(@"Green",@"Time Mark");
        case BSSpeechTimeMarkYellow:
            return NSLocalizedString(@"Yellow", @"Time Mark");
        case BSSpeechTimeMarkRed:
            return NSLocalizedString(@"Red",@"Time Mark");
        case BSSpeechTimeMarkBlink:
            return NSLocalizedString(@"Overtimed/Blink", @"Time Mark");
        case BSSpeechTimeMarkStop:
            return NSLocalizedString(@"Overtimed/Stop", @"Time Mark");
    }
    return @"(time mark)";
}
/*
+(NSSet *)keyPathsForValuesAffectingCurrentTimeMarkLabel
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:@"currentTimeMark", nil];
    });
    return set;
}

+(NSSet *)keyPathsForValuesAffectingCurrentTimeMark
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:@"currentTime", BSSpeechTimerModelAttributes.timeMarkGreen,BSSpeechTimerModelAttributes.timeMarkYellow,BSSpeechTimerModelAttributes.timeMarkRed,BSSpeechTimerModelAttributes.timeMarkBlink,BSSpeechTimerModelAttributes.timeMarkStop, nil];
    });
    return set;
}
 */

-(NSString *)startTimeShortDateLabel
{
    // TODO: return short date label
    return [[[self class] shortDateFormatter] stringFromDate:self.startTime];
}

-(NSString *)startTimeShortTimeLabel
{
    // TODO
    return [[[self class] shortTimeFormatter] stringFromDate:self.startTime];
}


#pragma mark NSManagedObject

-(void)awakeFromInsert
{
    [super awakeFromInsert];
    // default to 30 minutes hard stop time.
    self.primitiveTimeMarkStopValue = 30 * 60;
}
@end


NSString* const BSSpeechTimerModelTimeMarkChangedNotification = @"SpeechTimerModel/TimeMarkChanged";

NSString* const BSSpeechTimerModelTypeNameChangedNotification = @"SpeechTimerModel/TypeNameChanged";
