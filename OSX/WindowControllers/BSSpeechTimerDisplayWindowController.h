//
//  BSSpeechTimerDisplayWindowController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import <Cocoa/Cocoa.h>
#import "BSSpeechTimerWindowControllerOSX.h"

/**
 Displays timer indicators in a large window.
 */
@interface BSSpeechTimerDisplayWindowController : BSSpeechTimerWindowControllerOSX

+(NSRect) defaultFrameRectForScreen:(NSScreen*) presentationScreen;

-(IBAction)fullScreenInLargestScreen:(id)sender;

@end
