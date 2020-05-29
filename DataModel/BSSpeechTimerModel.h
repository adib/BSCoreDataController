#import "_BSSpeechTimerModel.h"
#import "BSSpeechTimeEntity.h"

// ---

// ---

@interface BSSpeechTimerModel : _BSSpeechTimerModel {}

@property (nonatomic,readonly) BSSpeechTimeMark currentTimeMark;

@property (nonatomic,readonly) NSTimeInterval currentTime;
@property (nonatomic,readonly) NSString* currentTimeLabel;


@property (nonatomic,readonly) NSString* timeMarkGreenLabel;
@property (nonatomic,readonly) NSString* timeMarkYellowLabel;
@property (nonatomic,readonly) NSString* timeMarkRedLabel;
@property (nonatomic,readonly) NSString* timeMarkBlinkLabel;
@property (nonatomic,readonly) NSString* timeMarkStopLabel;



-(BOOL) setTimeMark:(BSSpeechTimeMark) mark atTime:(NSTimeInterval) time;

//-(void) setTimeMarkFromSpeechTimerModel:(BSSpeechTimerModel*) src;


+(instancetype) objectWithSpeechTypeName:(NSString*) speechTypeName inManagedObjectContext:(NSManagedObjectContext*) objectContext;


@end



extern NSString* const BSSpeechTimerModelTimeMarkChangedNotification;
