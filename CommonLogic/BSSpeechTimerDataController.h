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

-(BSSpeechTimerLogic*) newSpeechTimerLogic;
-(BSSpeechHistoryLogic*) newSpeechHistoryLogic;
-(BSSpeechConfigLogic*) newSpeechConfigLogic;

@end



