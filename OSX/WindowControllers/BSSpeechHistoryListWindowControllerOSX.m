//
//  BSSpeechHistoryListWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"

@interface BSSpeechHistoryListWindowControllerOSX ()

@end

@implementation BSSpeechHistoryListWindowControllerOSX

#pragma mark NSObject

+(id)new
{
    BSSpeechHistoryListWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechHistoryListWindowControllerOSX"];
    return ctrl;
}

#pragma mark NSWindowController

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



@end
