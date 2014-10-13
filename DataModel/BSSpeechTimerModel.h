#import "_BSSpeechTimerModel.h"

// ---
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

typedef enum  {
	BSSpeechTimerStateStopped,
	BSSpeechTimerStateRunning,
	BSSpeechTimerStatePaused
} BSSpeechTimerState;

// ---

@interface BSSpeechTimerModel : _BSSpeechTimerModel {}

@property (nonatomic,readonly) BSSpeechTimeMark currentTimeMark;

@property (nonatomic,readonly) NSTimeInterval currentTime;
@property (nonatomic,readonly) NSString* currentTimeLabel;

@property (nonatomic,readonly) BSSpeechTimerState timerState;

@property (nonatomic,readonly) NSString* timeMarkGreenLabel;
@property (nonatomic,readonly) NSString* timeMarkYellowLabel;
@property (nonatomic,readonly) NSString* timeMarkRedLabel;
@property (nonatomic,readonly) NSString* timeMarkBlinkLabel;
@property (nonatomic,readonly) NSString* timeMarkStopLabel;
@property (nonatomic,readonly) NSString* currentTimeMarkLabel;

@property (nonatomic,readonly) NSString* startTimeShortDateLabel;
@property (nonatomic,readonly) NSString* startTimeShortTimeLabel;

-(NSTimeInterval) timeMark:(BSSpeechTimeMark)mark;

-(BOOL) setTimeMark:(BSSpeechTimeMark) mark atTime:(NSTimeInterval) time;

-(void) setTimeMarkFromSpeechTimerModel:(BSSpeechTimerModel*) src;


//-(NSTimeInterval) timeMark:(BSSpeechTimerProgress)mark;

-(void) startTimer;

-(void) pauseTimer;

-(void) resetTimer;

-(NSDate*) nextGreenTime;
-(NSDate*) nextYellowTime;
-(NSDate*) nextRedTime;
-(NSDate*) nextBlinkTime;
-(NSDate*) nextStopTime;


+(instancetype) objectWithSpeechTypeName:(NSString*) speechTypeName inManagedObjectContext:(NSManagedObjectContext*) objectContext;


@end



extern NSString* const BSSpeechTimerModelTimeMarkChangedNotification;
