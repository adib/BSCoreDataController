//
//  BSSpeechTimerWindowControllerOSX.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-09-13.
//
//

#import <Cocoa/Cocoa.h>

@class BSSpeechTimerLogic;
// ---
@interface BSSpeechTimerWindowControllerOSX : NSWindowController<NSWindowDelegate>

@property (nonatomic,weak) BSSpeechTimerLogic* speechTimerLogic;

-(void) reloadData;

@end


