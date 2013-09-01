//
//  BSSpeechTimerSettingsWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import "BSSpeechTimerSettingsWindowControllerOSX.h"

@interface BSSpeechTimerSettingsWindowControllerOSX ()

@end

@implementation BSSpeechTimerSettingsWindowControllerOSX

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
}

#pragma mark NSObject

+(id)new
{
    BSSpeechTimerSettingsWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechTimerSettingsWindowControllerOSX"];
    return ctrl;
}

@end
