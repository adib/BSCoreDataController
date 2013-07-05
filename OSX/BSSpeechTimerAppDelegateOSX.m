//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerViewControllerOSX.h"

@interface BSSpeechTimerAppDelegateOSX()
    @property (nonatomic,strong) BSSpeechTimerViewControllerOSX* speechTimerViewController;
@end

@implementation BSSpeechTimerAppDelegateOSX

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
    self.speechTimerViewController = [BSSpeechTimerViewControllerOSX new];
    [self.window setMovableByWindowBackground:YES];
    [self.window setContentView:self.speechTimerViewController.view];
}

@end
