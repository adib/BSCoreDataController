#import "_BSSpeechTimerModel.h"

// ---
typedef enum {
	BSSpeechTimerProgressNone,
	BSSpeechTimerProgressStarted,
	BSSpeechTimerProgressGreen,
	BSSpeechTimerProgressYellow,
	BSSpeechTimerProgressRed,
	BSSpeechTimerProgressBlink,
	// The "stop" time mark is primarily set to prevent the device from
	// running out of batteries due to a runaway timer since we keep the
	// device turned on while the timer is running.
	BSSpeechTimerProgressStop
} BSSpeechTimerProgress;

typedef enum  {
	BSSpeechTimerStateStopped,
	BSSpeechTimerStateRunning,
	BSSpeechTimerStatePaused
} BSSpeechTimerState;

// ---

@interface BSSpeechTimerModel : _BSSpeechTimerModel {}

@property (nonatomic,readonly) BSSpeechTimerProgress timerProgress;

@property (nonatomic,readonly) NSTimeInterval currentTime;

@property (nonatomic,readonly) BSSpeechTimerState timerState;

@property (nonatomic,readonly) NSString* timeMarkGreenLabel;
@property (nonatomic,readonly) NSString* timeMarkYellowLabel;
@property (nonatomic,readonly) NSString* timeMarkRedLabel;
@property (nonatomic,readonly) NSString* timeMarkBlinkLabel;
@property (nonatomic,readonly) NSString* timeMarkStopLabel;

-(BOOL) setTimeMark:(BSSpeechTimerProgress) mark atTime:(NSTimeInterval) time;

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

+(NSString*) timeComponentSeparator;


@end



extern NSString* const BSSpeechTimerModelTimeMarkChangedNotification;
