#import "FoundationAdditions.h"
#import "BSSpeechLog.h"

#import "BSSpeechTypeEntity.h"

#if !TARGET_OS_IPHONE
#include "BSUserInterfaceDefaults.h"
#endif

NSString* const BSSpeechLogKey = @"BSSpeechLogKey";

@interface BSSpeechLog ()

// Private interface goes here.

@end


@implementation BSSpeechLog

// Custom logic goes here.


+(NSArray*) defaultSortDescriptors
{
    static NSArray* sd;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sd = @[[NSSortDescriptor sortDescriptorWithKey:BSSpeechTimerModelAttributes.startTime ascending:YES]];
    });
    return sd;
}


+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.sortDescriptors = [[self class] defaultSortDescriptors];
    fetch.entity = [[self class] entityInManagedObjectContext:objectContext];
    fetch.predicate = [NSPredicate predicateWithFormat:@"%K == %@",BSSpeechLogAttributes.completed,@YES];
    NSArray* objects = [objectContext executeFetchRequest:fetch error:nil];
    return objects;
}

// MARK: - Logic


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


-(void) updateTimeMarkFromSpeechType:(id<BSSpeechTypeEntity>) speechType;
{
    if (speechType == nil) {
        return;
    }
    self.speechTypeName = speechType.speechTypeName;
    
    self.timeMarkGreen = speechType.timeMarkGreen;
    self.timeMarkYellow = speechType.timeMarkYellow;
    self.timeMarkRed = speechType.timeMarkRed;
    self.timeMarkBlink = speechType.timeMarkBlink;
    // set to the bigger stop time so that the timer doesn't stop whie re-selecting time.
    self.timeMarkStopValue = MAX(self.timeMarkStopValue,speechType.timeMarkStopValue);

}


#pragma mark Property Implementation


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


-(NSSet<NSString*>* _Nullable) oratorEmailAddressSet {
    id addresses = self.oratorEmailAddresses;
    if ([addresses isKindOfClass:[NSSet class]]) {
        return addresses;
    }
    return nil;
}

-(void) setOratorEmailAddressSet:(NSSet<NSString*>* _Nullable) addresses {
    self.oratorEmailAddresses = addresses;
}


#if !TARGET_OS_IPHONE
// these are used only on the Mac

-(BOOL)isTimeMarkGreen
{
    return [self currentTimeMark] == BSSpeechTimeMarkGreen;
}

+(NSSet *)keyPathsForValuesAffectingIsTimeMarkGreen
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkGreen,@"currentTime", nil];
    });
    return set;
}


-(BOOL)isTimeMarkYellow
{
    return [self currentTimeMark] == BSSpeechTimeMarkYellow;
}

+(NSSet *)keyPathsForValuesAffectingIsTimeMarkYellow
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkYellow,@"currentTime", nil];
    });
    return set;
}


-(BOOL)isTimeMarkRed
{
    return [self currentTimeMark] == BSSpeechTimeMarkRed;
}

+(NSSet *)keyPathsForValuesAffectingIsTimeMarkRed
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkRed,@"currentTime", nil];
    });
    return set;
}


-(BOOL)isTimeMarkBlink
{
    return [self currentTimeMark] == BSSpeechTimeMarkBlink;
}

+(NSSet *)keyPathsForValuesAffectingIsTimeMarkBlink
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkBlink,@"currentTime", nil];
    });
    return set;
}


-(BOOL)isTimeMarkStop
{
    return [self currentTimeMark] == BSSpeechTimeMarkStop;
}



+(NSSet *)keyPathsForValuesAffectingIsTimeMarkStop
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:BSSpeechTimerModelAttributes.timeMarkStop,@"currentTime", nil];
    });
    return set;
}


+(NSArray*) completedItemsInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.entity = [self entityInManagedObjectContext:objectContext];
    fetch.predicate = [NSPredicate predicateWithFormat:@"%K == YES",BSSpeechLogAttributes.completed];
    NSError* fetchError = nil;
    NSArray* items = [objectContext executeFetchRequest:fetch error:&fetchError];
    if (fetchError) {
        DDLogWarn(@"Error fetching speech history: %@",fetchError);
    }
    return items;
}
#endif // !TARGET_OS_IPHONE


+(BOOL) hasCompletedItemsInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.entity = [self entityInManagedObjectContext:objectContext];
    fetch.predicate = [NSPredicate predicateWithFormat:@"%K == YES",BSSpeechLogAttributes.completed];
    fetch.fetchLimit = 1;
    NSError* fetchError = nil;
    NSArray* items = [objectContext executeFetchRequest:fetch error:&fetchError];
    if (fetchError) {
        DDLogWarn(@"Error fetching speech history: %@",fetchError);
    }
    return items.count > 0;
}



@end
