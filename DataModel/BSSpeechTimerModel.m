#import "BSSpeechTimerModel.h"
#import "FoundationAdditions.h"
#import "TimeUtilities.h"
//#import "BSTimeIntervalToTimeStringValueTransformer.h"
#import "BSTimeIntervalFormatter.h"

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
    /*
    // TODO: remove this and use the from BSTimeIntervalToTimeStringValueTransformer instance
	int hours,mins;
    float secs;
    NSString* separator = [NSLocale timeComponentSeparator];
	BSSplitTimeInterval(timeInterval, &hours, &mins, &secs);
	if (hours == 0) {
		return [NSString stringWithFormat:@"%02d%@%02d", mins,separator,(int)floor(secs)];
	} else {
		return [NSString stringWithFormat:@"%02d%@%02d%@%02d",hours,separator,mins,separator,(int)floor(secs)];
	}
     */
    //return [[BSTimeIntervalToTimeStringValueTransformer defaultInstance] transformedValue:@(timeInterval)];
    return [[BSTimeIntervalFormatter defaultInstance] stringForObjectValue:@(timeInterval)];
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

#pragma mark Queries

+(instancetype) objectWithSpeechTypeName:(NSString*) speechTypeName inManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [self entityInManagedObjectContext:objectContext];
    [fetchRequest setEntity:entity];
    // Specify criteria for filtering which objects to fetch
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"%K == %@",BSSpeechTimerModelAttributes.speechTypeName,speechTypeName];
    [fetchRequest setPredicate:predicate];
    [fetchRequest setFetchLimit:1];
    // Specify how the fetched objects should be sorted
    
    NSError *error = nil;
    NSArray *fetchedObjects = [objectContext executeFetchRequest:fetchRequest error:&error];
    if (fetchedObjects == nil) {
        DDLogError(@"Could not run fetch %@ error is %@",predicate,error);
    }
    
    return [fetchedObjects firstObject];
}

#pragma mark Interface Implementation


-(BOOL) setTimeMark:(BSSpeechTimeMark) mark atTime:(NSTimeInterval) time
{
	NSTimeInterval delta;
	BOOL success = NO;
	switch (mark) {
		case BSSpeechTimeMarkGreen:
			delta = time - self.primitiveTimeMarkGreenValue;
			self.primitiveTimeMarkGreenValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkYellow:
			delta = time - self.primitiveTimeMarkYellowValue;
			self.primitiveTimeMarkYellowValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkRed:
			delta = time - self.primitiveTimeMarkRedValue;
			self.primitiveTimeMarkRedValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkBlink:
			delta = time - self.primitiveTimeMarkBlinkValue;
			self.primitiveTimeMarkBlinkValue = time;
			success = YES;
			break;
		case BSSpeechTimeMarkStop:
			delta = time - self.primitiveTimeMarkStopValue;
			self.primitiveTimeMarkStopValue = time;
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
            if (self.primitiveTimeMarkGreenValue > self.primitiveTimeMarkYellowValue) {
                self.timeMarkYellow = self.timeMarkGreen;
            }
            if (self.primitiveTimeMarkYellowValue > self.primitiveTimeMarkRedValue) {
                self.timeMarkRed = self.timeMarkYellow;
            }
            if (self.primitiveTimeMarkRedValue > self.primitiveTimeMarkBlinkValue + redBlinkDelta) {
                self.primitiveTimeMarkBlinkValue = self.primitiveTimeMarkRedValue + redBlinkDelta;
            }
            if (self.primitiveTimeMarkBlinkValue > self.primitiveTimeMarkStopValue + stopBlinkDelta) {
                self.primitiveTimeMarkStopValue = self.primitiveTimeMarkBlinkValue + stopBlinkDelta;
            }
        } else if (delta < 0) {
            // decrease in time
            if (self.primitiveTimeMarkStopValue < self.primitiveTimeMarkBlinkValue) {
                self.timeMarkBlink = self.timeMarkStop;
            }
            if (self.primitiveTimeMarkBlinkValue < self.primitiveTimeMarkRedValue) {
                self.timeMarkRed = self.timeMarkBlink;
            }
            if (self.primitiveTimeMarkRedValue < self.primitiveTimeMarkYellowValue) {
                self.timeMarkYellow = self.timeMarkRed;
            }
            
            if (self.primitiveTimeMarkYellowValue < self.primitiveTimeMarkGreenValue) {
                self.timeMarkGreen = self.timeMarkYellow;
            }
        }

		if (self.primitiveTimeMarkGreenValue < 0) {
			self.primitiveTimeMarkGreenValue = 0;
		}
		if (self.primitiveTimeMarkYellowValue < 0) {
			self.primitiveTimeMarkYellowValue = 0;
		}
		if (self.primitiveTimeMarkRedValue < 0) {
			self.primitiveTimeMarkRedValue = 0;
		}
		if (self.primitiveTimeMarkBlinkValue < 0) {
			self.primitiveTimeMarkBlinkValue = 0;
		}
		if (self.primitiveTimeMarkStopValue < 0) {
			self.primitiveTimeMarkStopValue = 0;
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
        DDLogDebug(@"Double start");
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
		DDLogDebug(@"double pause.");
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

+(NSSet *)keyPathsForValuesAffectingCurrentTime
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.startTime,BSSpeechTimerModelAttributes.stopTime,BSSpeechTimerModelAttributes.accumulator, nil];
    });
    return set;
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


/*
-(void)setTimeMarkGreenLabel:(NSString *)timeMarkGreenLabel
{
    NSString* timeMarkLabel = timeMarkGreenLabel;
    NSString* separator = [NSLocale timeComponentSeparator];
    NSArray* components = [timeMarkLabel componentsSeparatedByString:separator];
    NSUInteger componentsCount = components.count;
    int hours = 0;
    int minutes;
    float seconds;
    if (componentsCount == 3) {
        hours = [components[0] intValue];
        minutes = [components[1] intValue];
        seconds  = [components[]]
    }
}
 */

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

+(NSSet*) keyPathsForValuesAffectingTimeMarkGreen
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkYellow,BSSpeechTimerModelAttributes.timeMarkRed,BSSpeechTimerModelAttributes.timeMarkBlink,BSSpeechTimerModelAttributes.timeMarkStop,nil];
    });
    return set;
}

+(NSSet*) keyPathsForValuesAffectingTimeMarkYellow
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkGreen,BSSpeechTimerModelAttributes.timeMarkRed,BSSpeechTimerModelAttributes.timeMarkBlink,BSSpeechTimerModelAttributes.timeMarkStop,nil];
    });
    return set;
}

+(NSSet*) keyPathsForValuesAffectingTimeMarkRed
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkGreen,BSSpeechTimerModelAttributes.timeMarkYellow,BSSpeechTimerModelAttributes.timeMarkBlink,BSSpeechTimerModelAttributes.timeMarkStop,nil];
    });
    return set;
}

+(NSSet*) keyPathsForValuesAffectingTimeMarkBlink
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkGreen,BSSpeechTimerModelAttributes.timeMarkYellow,BSSpeechTimerModelAttributes.timeMarkRed,BSSpeechTimerModelAttributes.timeMarkStop,nil];
    });
    return set;
}

+(NSSet*) keyPathsForValuesAffectingTimeMarkStop
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkGreen,BSSpeechTimerModelAttributes.timeMarkYellow,BSSpeechTimerModelAttributes.timeMarkRed,BSSpeechTimerModelAttributes.timeMarkBlink,nil];
    });
    return set;
}


-(void)setTimeMarkGreen:(NSNumber *)timeMarkGreen
{
    if (!timeMarkGreen) {
        return;
    }
    if (![self.timeMarkGreen isEqual:timeMarkGreen]) {
        [self willChangeValueForKey:@"timeMarkGreen"];
        [self setTimeMark:BSSpeechTimeMarkGreen atTime:[timeMarkGreen doubleValue]];
        [self didChangeValueForKey:@"timeMarkGreen"];
    }
}


-(void)setTimeMarkYellow:(NSNumber *)timeMarkYellow
{
    if (!timeMarkYellow) {
        return;
    }

    if (![self.timeMarkYellow isEqual:timeMarkYellow]) {
        [self willChangeValueForKey:@"timeMarkYellow"];
        [self setTimeMark:BSSpeechTimeMarkYellow atTime:[timeMarkYellow doubleValue]];
        [self didChangeValueForKey:@"timeMarkYellow"];
    }
}


-(void)setTimeMarkRed:(NSNumber *)timeMarkRed
{
    if (!timeMarkRed) {
        return;
    }

    if (![self.timeMarkRed isEqual:timeMarkRed]) {
        [self willChangeValueForKey:@"timeMarkRed"];
        [self setTimeMark:BSSpeechTimeMarkRed atTime:[timeMarkRed doubleValue]];
        [self didChangeValueForKey:@"timeMarkRed"];
    }
}


-(void)setTimeMarkBlink:(NSNumber *)timeMarkBlink
{
    // may be null, so just use isEqual
    if (![self.timeMarkBlink isEqual:timeMarkBlink]) {
        [self willChangeValueForKey:@"timeMarkBlink"];
        [self setTimeMark:BSSpeechTimeMarkBlink atTime:[timeMarkBlink doubleValue]];
        [self didChangeValueForKey:@"timeMarkBlink"];
    }
}


-(void)setTimeMarkStop:(NSNumber *)timeMarkStop
{
    if (!timeMarkStop) {
        return;
    }

    if (![self.timeMarkStop isEqual:timeMarkStop]) {
        [self willChangeValueForKey:@"timeMarkStop"];
        [self setTimeMark:BSSpeechTimeMarkStop atTime:[timeMarkStop doubleValue]];
        [self didChangeValueForKey:@"timeMarkStop"];
    }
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
            return NSLocalizedString(@"Blink", @"Time Mark");
        case BSSpeechTimeMarkStop:
            return NSLocalizedString(@"Stop", @"Time Mark");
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
    //self.primitiveSpeechTypeName = NSLocalizedString(, <#comment#>)
    self.primitiveTimeMarkGreenValue = 60;
    self.primitiveTimeMarkYellowValue = 90;
    self.primitiveTimeMarkRedValue = 120;
    self.primitiveTimeMarkBlinkValue = 150;
    // default to 30 minutes hard stop time.
    self.primitiveTimeMarkStopValue = 30 * 60;
}
@end


NSString* const BSSpeechTimerModelTimeMarkChangedNotification = @"SpeechTimerModel/TimeMarkChanged";

NSString* const BSSpeechTimerModelTypeNameChangedNotification = @"SpeechTimerModel/TypeNameChanged";
