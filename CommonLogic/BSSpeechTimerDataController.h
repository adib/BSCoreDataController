//
//  BSSpeechTimerDataController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//


#import "BSCoreDataController.h"


@class BSSpeechTimerLogic;
@class BSSpeechHistoryLogic;
@class BSSpeechConfigLogic;

// ---

@interface BSSpeechTimerDataController : BSCoreDataController


@property (nonatomic,strong,readonly) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readonly) BSSpeechHistoryLogic* speechHistoryLogic;
@property (nonatomic,strong,readonly) BSSpeechConfigLogic* speechConfigLogic;

-(BSSpeechTimerLogic*) newSpeechTimerLogic;
-(BSSpeechHistoryLogic*) newSpeechHistoryLogic;
-(BSSpeechConfigLogic*) newSpeechConfigLogic;

@end



