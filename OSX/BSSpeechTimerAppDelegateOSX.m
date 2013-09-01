//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"

@interface BSSpeechTimerAppDelegateOSX()


@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,strong,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;

@end

@implementation BSSpeechTimerAppDelegateOSX

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
    // [self.speechTimerDisplayWindowController showWindow:nil];
    //[self.speechTimerControlWindowController showWindow:nil];
    [self.speechHistoryListWindowController showWindow:nil];
}

#pragma mark Property Access

@synthesize speechTimerDisplayWindowController = _speechTimerDisplayWindowController;

-(BSSpeechTimerDisplayWindowController *)speechTimerDisplayWindowController
{
    if (!_speechTimerDisplayWindowController) {
        _speechTimerDisplayWindowController = [BSSpeechTimerDisplayWindowController new];
    }
    return _speechTimerDisplayWindowController;
}


@synthesize speechTimerControlWindowController = _speechTimerControlWindowController;

-(BSSpeechTimerControlWindowController *)speechTimerControlWindowController
{
    if (!_speechTimerControlWindowController) {
        _speechTimerControlWindowController = [BSSpeechTimerControlWindowController new];
    }
    return _speechTimerControlWindowController;
}

@synthesize speechHistoryListWindowController = _speechHistoryListWindowController;

-(BSSpeechHistoryListWindowControllerOSX *)speechHistoryListWindowController
{
    if (!_speechHistoryListWindowController) {
        _speechHistoryListWindowController = [BSSpeechHistoryListWindowControllerOSX new];
    }
    return _speechHistoryListWindowController;
}

@end
