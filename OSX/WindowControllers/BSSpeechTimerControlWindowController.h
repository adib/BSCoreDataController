//
//  BSSpeechTimerControlWindowController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import <Cocoa/Cocoa.h>
#import "BSSpeechTimerWindowControllerOSX.h"

//---

@interface BSSpeechTimerControlWindowController : BSSpeechTimerWindowControllerOSX

+(NSRect) defaultFrameRectForScreen:(NSScreen*) screen;

@end
