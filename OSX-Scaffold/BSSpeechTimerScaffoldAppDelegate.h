//
//  BSAppDelegate.h
//  SpeechTimerScaffold
//
//  Created by Sasmito Adibowo on 22-06-13.
//
//

#import <Cocoa/Cocoa.h>

@interface BSSpeechTimerScaffoldAppDelegate : NSObject <NSApplicationDelegate>

@property (assign) IBOutlet NSWindow *window;

-(IBAction) showTransparentWindow:(id) sender;

-(IBAction)showTransparentPanel:(id)sender;
@end
