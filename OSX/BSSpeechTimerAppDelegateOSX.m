//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerViewControllerOSX.h"
#import "BSSpeechTimerDisplayWindowController.h"

@interface BSSpeechTimerAppDelegateOSX()
    @property (nonatomic,strong) BSSpeechTimerViewControllerOSX* speechTimerViewController;

@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@end

@implementation BSSpeechTimerAppDelegateOSX

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
    /*
    self.speechTimerViewController = [BSSpeechTimerViewControllerOSX new];
    [self.window setMovableByWindowBackground:YES];
    [self.window setContentView:self.speechTimerViewController.view];
     */
    [self.speechTimerDisplayWindowController showWindow:nil];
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

@end
