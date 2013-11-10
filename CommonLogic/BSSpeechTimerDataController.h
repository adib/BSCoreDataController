//
//  BSSpeechTimerDataController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//

#import "SynthesizeSingleton.h"

#import "BSCoreDataController.h"

@interface BSSpeechTimerDataController : BSCoreDataController

-(IBAction)showSpeechTypesWindow:(id)sender;

@end

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerDataController)