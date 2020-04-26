#import "_BSSpeechLog.h"

#import "BSSpeechLogEntry.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechLog : _BSSpeechLog <BSSpeechLogEntry> {}
// Custom logic goes here.
+(NSArray*) defaultSortDescriptors;
+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext;

#if !TARGET_OS_IPHONE
// these are used only on the Mac
@property (nonatomic,readonly) BOOL isTimeMarkGreen;
@property (nonatomic,readonly) BOOL isTimeMarkYellow;
@property (nonatomic,readonly) BOOL isTimeMarkRed;
@property (nonatomic,readonly) BOOL isTimeMarkBlink;
@property (nonatomic,readonly) BOOL isTimeMarkStop;
+(NSArray*) completedItemsInManagedObjectContext:(NSManagedObjectContext*) objectContext;
+(BOOL) hasCompletedItemsInManagedObjectContext:(NSManagedObjectContext*) objectContext;

#endif

@property (nonatomic,readonly) BSSpeechTimerState timerState;


-(void) startTimer;

-(void) pauseTimer;

-(void) resetTimer;


-(NSDate* _Nullable) nextGreenTime;
-(NSDate* _Nullable) nextYellowTime;
-(NSDate* _Nullable) nextRedTime;
-(NSDate* _Nullable) nextBlinkTime;
-(NSDate* _Nullable) nextStopTime;

-(NSTimeInterval) timeMark:(BSSpeechTimeMark)mark;


@end

extern NSString* const BSSpeechLogKey;

NS_ASSUME_NONNULL_END

