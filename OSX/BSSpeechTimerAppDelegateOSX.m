//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import "FoundationAdditions.h"
#import "AppKitAdditions.h"
#import "BSSpeechTimerDataController.h"
#import "BSUserInterfaceDefaults.h"

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"
#import "BSSpeechTimerSettingsWindowControllerOSX.h"

@interface BSSpeechTimerAppDelegateOSX()

@property (weak) IBOutlet NSMenuItem *timerControlsMenuItem;
@property (weak) IBOutlet NSMenuItem *timerDisplayMenuItem;
@property (weak) IBOutlet NSMenuItem *speechHistoryMenuItem;
@property (weak) IBOutlet NSMenuItem *speechTypesMenuItem;

/*
@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,strong,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,strong,readonly) BSSpeechConfigWindowControllerOSX* speechConfigViewController;
 */
@property (nonatomic,strong,readonly) BSSpeechTimerSettingsWindowControllerOSX* speechTimerSettingsWindowController;

@property (nonatomic,strong,readonly) NSString* applicationSupportFolderName;


@property (nonatomic,copy) NSDictionary* launchInfo;

@end



@implementation BSSpeechTimerAppDelegateOSX

-(void) actionSender:(id)sender toggleWindowController:(NSWindowController*) ctrl updatingMenuItem:(NSMenuItem*) menuItem
{
    NSWindow* window = ctrl.window;
    if (window.isVisible) {
        [window orderOut:sender];
        [menuItem setState:NSOffState];
    } else {
        [ctrl showWindow:sender];
        [menuItem setState:NSOnState];
    }
}


// hockeyApp wants this
- (void)showMainApplicationWindow
{
    
    /*
    [self openDocumentsWithCompletionHandler:^(NSArray *openDocuments) {
        BSSpeechTimerDocument* document = [openDocuments firstObject];
        self.document = document;
    }];
     */
    BSSpeechTimerDataController* ctrl = [BSSpeechTimerDataController defaultInstance];
    [ctrl openWithCompletionHandler:^(BOOL success) {
        BSDebugLog(@"Open success: %@",@(success));
        if(success) {
            NSWindowController* timerDisplayWindowController = ctrl.speechTimerDisplayWindowController;
            NSWindowController* timerControlWindowController = ctrl.speechTimerControlWindowController;
            
            NSWindow* timerDisplayWindow = timerDisplayWindowController.window;
            NSWindow* timerControlWindow = timerControlWindowController.window;
            
            NSScreen* timerControlScreen = timerControlWindow.screen;
            BSDebugLog(@"Control screen: %@",timerControlScreen);
            if (timerControlWindow.screen == timerDisplayWindow.screen) {
                BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
                NSSize windowGap = [params[@"windowGapSize"] sizeValue];
                NSRect screenFrame = [timerControlScreen visibleFrame];
                NSRect timerControlFrame = [timerControlWindow frame];
                NSRect timerDisplayFrame = [timerDisplayWindow frame];
                
                timerControlFrame.origin.y = screenFrame.origin.y + windowGap.height;
                timerControlFrame.origin.x = screenFrame.origin.x + screenFrame.size.width - windowGap.width - timerControlFrame.size.width;
                
                timerDisplayFrame.origin.y = screenFrame.origin.y + windowGap.height;
                timerDisplayFrame.origin.x = screenFrame.origin.x + windowGap.width;
                timerDisplayFrame.size.width = screenFrame.size.width - windowGap.width * 3 - timerControlFrame.size.width;
                timerDisplayFrame.size.height = screenFrame.size.height - windowGap.height * 2;
                
                [timerControlWindow setFrame:timerControlFrame display:NO];
                [timerDisplayWindow setFrame:timerDisplayFrame display:NO];
            }
            
        } else {
            // TODO: show some kind of error?
        }
    }];
}

#pragma mark NSObject

+(void)initialize
{
    if (self == [BSSpeechTimerAppDelegateOSX class]) {
        
    }
}

#pragma mark NSApplicationDelegate


-(void)applicationWillFinishLaunching:(NSNotification *)notification
{
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
    // [self.speechTimerDisplayWindowController showWindow:nil];
    //[self.speechTimerControlWindowController showWindow:nil];
    /*
    [self.speechHistoryListWindowController showWindow:nil];
    [self.speechConfigViewController showWindow:nil];
     */
    self.launchInfo = aNotification.userInfo;
    [self showMainApplicationWindow];
}

#pragma mark NSResponder

#pragma mark Property Access
/*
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

@synthesize speechConfigViewController = _speechConfigViewController;

-(BSSpeechConfigWindowControllerOSX *)speechConfigViewController
{
    if (!_speechConfigViewController) {
        _speechConfigViewController = [BSSpeechConfigWindowControllerOSX new];
    }
    return _speechConfigViewController;
}
 */

@synthesize speechTimerSettingsWindowController = _speechTimerSettingsWindowController;

-(BSSpeechTimerSettingsWindowControllerOSX *)speechTimerSettingsWindowController
{
    if (!_speechTimerSettingsWindowController) {
        _speechTimerSettingsWindowController = [BSSpeechTimerSettingsWindowControllerOSX new];
    }
    return _speechTimerSettingsWindowController;
}

@synthesize applicationSupportFolderName = _applicationSupportFolderName;

-(NSString*) applicationSupportFolderName {
	if (!_applicationSupportFolderName) {
        NSError* setupError = nil;
        _applicationSupportFolderName = BSSetupApplicationSupportFolder(&setupError);
        if (setupError) {
            BSErrorLog(@"Error creating application support folder: %@",setupError);
        }
	}
	return _applicationSupportFolderName;
}


#pragma mark Action Handlers


- (IBAction)showPreferencesWindow:(id)sender
{
    [self.speechTimerSettingsWindowController showWindow:sender];
}

-(IBAction)showTimerControlsWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:[BSSpeechTimerDataController defaultInstance].speechTimerControlWindowController updatingMenuItem:self.timerControlsMenuItem];
}

-(IBAction)showTimerDisplayWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:[BSSpeechTimerDataController defaultInstance].speechTimerDisplayWindowController updatingMenuItem:self.timerDisplayMenuItem];
}

-(IBAction)showSpeechHistoryWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:[BSSpeechTimerDataController defaultInstance].speechHistoryListWindowController updatingMenuItem:self.speechHistoryMenuItem];
}

-(IBAction)showSpeechTypesWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:[BSSpeechTimerDataController defaultInstance].speechConfigWindowController updatingMenuItem:self.speechTypesMenuItem];
}

@end
