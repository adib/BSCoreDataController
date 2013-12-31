//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import <Crashlytics/Crashlytics.h>

#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSFeatureManager_AppStore.h"
#import "AppKitAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechTimerLogic.h"

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"
#import "BSSpeechTimerSettingsWindowControllerOSX.h"

@interface BSSpeechTimerAppDelegateOSX() <NSWindowRestoration,NSMenuDelegate>

@property (weak) IBOutlet NSMenu *windowMenu;
@property (weak) IBOutlet NSMenuItem *timerControlsMenuItem;
@property (weak) IBOutlet NSMenuItem *timerDisplayMenuItem;
@property (weak) IBOutlet NSMenuItem *speechHistoryMenuItem;
@property (weak) IBOutlet NSMenuItem *speechTypesMenuItem;

@property (nonatomic,strong,readonly) BSSpeechTimerSettingsWindowControllerOSX* speechTimerSettingsWindowController;

@property (nonatomic,strong,readonly) NSString* applicationSupportFolderName;

@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,strong,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,strong,readonly) BSSpeechConfigWindowControllerOSX* speechConfigWindowController;

@property (nonatomic,copy) NSDictionary* launchInfo;

@property (nonatomic,strong,readonly) NSMapTable* menuItemToWindowMap;

@end

NSString* const BSSpeechTimerControlWindowIdentifier = @"BSSpeechTimerControlWindowIdentifier";
NSString* const BSSpeechTimerDisplayWindowIdentifier = @"BSSpeechTimerDisplayWindowIdentifier";
NSString* const BSSpeechHistoryListWindowIdentifier = @"BSSpeechHistoryListWindowIdentifier";
NSString* const BSSpeechConfigWindowIdentifier = @"BSSpeechConfigWindowIdentifier";

NSString* const BSSpeechTimerAppDelegateErrorDomain = @"BSSpeechTimerAppDelegateErrorDomain";

enum {
    BSSpeechTimerAppDelegateErrorNone,
    BSSpeechTimerAppDelegateErrorUnknownRestorationIdentifier
};

@implementation BSSpeechTimerAppDelegateOSX {
    BSSpeechTimerDataController* _speechTimerDataController;
}

-(void) actionSender:(id)sender toggleWindowController:(NSWindowController*) ctrl updatingMenuItem:(NSMenuItem*) menuItem
{
    NSWindow* window = ctrl.window;
    if ([window isVisible]) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            // need to start it on a different cycle otherwise it may only work the second time it's closed whenever it was opened initially.
            [window performClose:nil];
        }];
    } else {
        [window makeKeyAndOrderFront:sender];
    }
}


-(void) setupWindowController:(NSWindowController*) ctrl restorationIdentifier:(NSString*) restorationIdentifier toggleMenuItem:(NSMenuItem*) menuItem
{
    NSWindow* window = ctrl.window;
    if (restorationIdentifier) {
        window.restorationClass = [self class];
        window.restorable = YES;
        window.identifier = restorationIdentifier;
    }
    
    if (menuItem) {
        [self.menuItemToWindowMap setObject:window forKey:menuItem];
    }
}



#pragma mark Notification Handlers

-(void) timerLogicStateChanged:(NSNotification*) notification
{
    [[NSApplication sharedApplication] invalidateRestorableState];
}

-(void) handleShouldSave:(NSNotification*) notification
{
    [_speechTimerDataController autosaveWithCompletionHandler:^(BOOL success) {
        BSDebugLog(@"Autosave success: %@",@(success));
    }];
}

#pragma mark NSObject

+(void)initialize
{
    if (self == [BSSpeechTimerAppDelegateOSX class]) {
        BSFeatureManager* mgr =[BSFeatureManager_AppStore new];
        [BSFeatureManager setDefaultInstance:mgr];
        mgr.allOptionalFeatureIdentifiers = @[BSSpeechTimerInAppCustomSpeechTypesProductID];
    }
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark NSApplicationDelegate


-(void)applicationWillFinishLaunching:(NSNotification *)notification
{
    NSDictionary* userDefaults = [NSDictionary dictionaryWithContentsOfURL:[[NSBundle mainBundle] URLForResource:@"UserDefaults" withExtension:@"plist"]];
    [[NSUserDefaults standardUserDefaults] registerDefaults:userDefaults];
    
    // TODO: uncomment this once we got the App Store entry verified.
    // [[BSFeatureManager defaultInstance] startupVerifyStart];
}


- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
#ifdef NDEBUG
    [Crashlytics startWithAPIKey:@"7d4879a85a7c0641f192d541cf263f0337c3b02c"];
#endif

    NSDictionary* userInfo = aNotification.userInfo;
    self.launchInfo = userInfo;
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(timerLogicStateChanged:) name:BSSpeechTimerLogicSpeechLogAddedNotification object:nil];
    [nc addObserver:self selector:@selector(timerLogicStateChanged:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
    [nc addObserver:self selector:@selector(timerLogicStateChanged:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:nil];
    [nc addObserver:self selector:@selector(handleShouldSave:) name:BSSpeechTimerShouldSaveNotification object:nil];

    if (!_speechTimerDataController) {
        _speechTimerDataController = [BSSpeechTimerDataController new];
    }

    BSSpeechTimerDataController* ctrl = _speechTimerDataController;
    [ctrl openWithCompletionHandler:^(BOOL success) {
        BSDebugLog(@"Open success: %@",@(success));
        if(success) {
            [ctrl.speechConfigLogic setupSpeechTypes];
            [ctrl.speechTimerLogic wakeUp];
            [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerDataAvailableNotification object:ctrl];
            
            if ([userInfo[NSApplicationLaunchIsDefaultLaunchKey] boolValue]) {
                [self.speechTimerControlWindowController.window makeKeyAndOrderFront:nil];
                [self.speechTimerDisplayWindowController.window orderFront:nil];
            }
            
        } else {
            // TODO: show some kind of error?
        }
    }];
}

- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)app
{
    if (!_speechTimerDataController) {
        return NSTerminateNow;
    }
    
    void (^saveAndQuit)() = ^{
        [_speechTimerDataController autosaveWithCompletionHandler:^(BOOL success) {
            [app replyToApplicationShouldTerminate:success];
        }];
    };
    
    // don't depend whether UI preservation was done or not, ask anyway if the timing is in progress since the user may lose data if not.
    if ([_speechTimerDataController.speechTimerLogic timerStarted]) {

        NSWindow* keyWindow = [app keyWindow];
        NSString* otherButtonMessage = nil;
        void (^alertHandler)(NSModalResponse) = ^(NSModalResponse returnCode) {
            if (returnCode == NSAlertAlternateReturn) {
                saveAndQuit();
                return;
            } else if(returnCode == NSAlertOtherReturn) {
                [self.speechTimerControlWindowController.window makeKeyAndOrderFront:nil];
            }
            [app replyToApplicationShouldTerminate:NO];
        };
        if (keyWindow != self.speechTimerControlWindowController.window) {
            otherButtonMessage = NSLocalizedString(@"Show Timer Controls", @"Quit Message");
        }
        NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Timing in Progress", @"Quit Message") defaultButton:NSLocalizedString(@"Keep Timing", @"Quit Alert") alternateButton:NSLocalizedString(@"Abandon and Quit", @"Quit Alert") otherButton:otherButtonMessage informativeTextWithFormat:NSLocalizedString(@"Quitting will abandon your current timing session.", @"Quit alert")];
        if (keyWindow) {
            [alert beginSheetModalForWindow:keyWindow completionHandler:alertHandler];
        } else {
            alertHandler([alert runModal]);
        }
        return NSTerminateLater;
    }

    saveAndQuit();
    return NSTerminateLater;
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)theApplication hasVisibleWindows:(BOOL)flag
{
    BSDebugLog(@"handling reopen, visible windows: %@",@(flag));
    if (flag) {
        return YES;
    }
    [self.speechTimerControlWindowController.window makeKeyAndOrderFront:self];
    return NO;
}

#pragma mark State Restoration

- (void)application:(NSApplication *)app willEncodeRestorableState:(NSCoder *)coder
{
    if (_speechTimerDataController) {
        [coder encodeObject:_speechTimerDataController forKey:@"defaultSpeechTimerDataController"];
    }
}

-(void)application:(NSApplication *)app didDecodeRestorableState:(NSCoder *)coder
{
    _speechTimerDataController = [coder decodeObjectOfClass:[BSSpeechTimerDataController class] forKey:@"defaultSpeechTimerDataController"];
}



#pragma mark NSResponder

#pragma mark NSWindowRestoration

+ (void)restoreWindowWithIdentifier:(NSString *)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow *, NSError *))completionHandler
{
    BSSpeechTimerAppDelegateOSX* appDelegate = (BSSpeechTimerAppDelegateOSX*) [[NSApplication sharedApplication] delegate];
    NSWindowController* windowCtrl = nil;
    if ([identifier isEqualToString:BSSpeechTimerControlWindowIdentifier]) {
        windowCtrl = appDelegate.speechTimerControlWindowController;
    } else if([identifier isEqualToString:BSSpeechTimerDisplayWindowIdentifier]) {
        windowCtrl = appDelegate.speechTimerDisplayWindowController;
    } else if([identifier isEqualToString:BSSpeechHistoryListWindowIdentifier]) {
        windowCtrl = appDelegate.speechHistoryListWindowController;
    } else if([identifier isEqualToString:BSSpeechConfigWindowIdentifier]) {
        windowCtrl = appDelegate.speechConfigWindowController;
    }
    
    if (windowCtrl) {
        completionHandler(windowCtrl.window,nil);
        return;
    }
    
    // fall through. We need to always call completionHandler before returning.
    NSDictionary* userInfo = @{
        NSLocalizedDescriptionKey: [NSString stringWithFormat:NSLocalizedString(@"Unknown restoration identifier: %@",@"error message"),identifier]
    };
    NSError* error = [NSError errorWithDomain:BSSpeechTimerAppDelegateErrorDomain code:BSSpeechTimerAppDelegateErrorUnknownRestorationIdentifier userInfo:userInfo];
    completionHandler(nil,error);
}

#pragma mark NSMenuDelegate

#pragma mark NSMenuValidation

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    NSWindow* window = [self.menuItemToWindowMap objectForKey:menuItem];
    if (window) {
        [menuItem setState:window.isVisible ? NSOnState : NSOffState];
    }
    return YES;
}


#pragma mark Property Access



@synthesize speechTimerSettingsWindowController = _speechTimerSettingsWindowController;

-(BSSpeechTimerSettingsWindowControllerOSX *)speechTimerSettingsWindowController
{
    if (!_speechTimerSettingsWindowController) {
        _speechTimerSettingsWindowController = [BSSpeechTimerSettingsWindowControllerOSX new];
    }
    return _speechTimerSettingsWindowController;
}


@synthesize speechTimerDisplayWindowController = _speechTimerDisplayWindowController;

-(BSSpeechTimerDisplayWindowController *)speechTimerDisplayWindowController
{
    if (!_speechTimerDisplayWindowController) {
    	BSSpeechTimerDisplayWindowController* ctrl = [BSSpeechTimerDisplayWindowController new];
        ctrl.speechTimerLogic = _speechTimerDataController.speechTimerLogic;
        [self setupWindowController:ctrl restorationIdentifier:BSSpeechTimerDisplayWindowIdentifier toggleMenuItem:self.timerDisplayMenuItem];
        _speechTimerDisplayWindowController  = ctrl;
    }
    return _speechTimerDisplayWindowController;
}

@synthesize speechTimerControlWindowController = _speechTimerControlWindowController;

-(BSSpeechTimerControlWindowController *)speechTimerControlWindowController
{
    if (!_speechTimerControlWindowController) {
    	BSSpeechTimerControlWindowController* ctrl = [BSSpeechTimerControlWindowController new];
        if (_speechTimerDataController) {
            ctrl.speechTimerLogic = _speechTimerDataController.speechTimerLogic;
            [ctrl reloadData];
        }
        [self setupWindowController:ctrl restorationIdentifier:BSSpeechTimerControlWindowIdentifier toggleMenuItem:self.timerControlsMenuItem];
        _speechTimerControlWindowController = ctrl;
    }
    return _speechTimerControlWindowController;
}

@synthesize speechHistoryListWindowController = _speechHistoryListWindowController;

-(BSSpeechHistoryListWindowControllerOSX *)speechHistoryListWindowController
{
    if (!_speechHistoryListWindowController) {
    	BSSpeechHistoryListWindowControllerOSX* ctrl = [BSSpeechHistoryListWindowControllerOSX new];
        ctrl.speechHistoryLogic = _speechTimerDataController.speechHistoryLogic;
        [self setupWindowController:ctrl restorationIdentifier:BSSpeechHistoryListWindowIdentifier toggleMenuItem:self.speechHistoryMenuItem];
        _speechHistoryListWindowController = ctrl;
    }
    return _speechHistoryListWindowController;
}


@synthesize speechConfigWindowController = _speechConfigWindowController;

-(BSSpeechConfigWindowControllerOSX *)speechConfigWindowController
{
    if (!_speechConfigWindowController) {
        _speechConfigWindowController= [BSSpeechConfigWindowControllerOSX new];
        _speechConfigWindowController.managedObjectContext = _speechTimerDataController.managedObjectContext;
        [self setupWindowController:_speechConfigWindowController restorationIdentifier:BSSpeechConfigWindowIdentifier toggleMenuItem:self.speechTypesMenuItem];
    }
    return _speechConfigWindowController;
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

@synthesize menuItemToWindowMap = _menuItemToWindowMap;

-(NSMapTable *)menuItemToWindowMap
{
    if (!_menuItemToWindowMap) {
        _menuItemToWindowMap = [NSMapTable weakToWeakObjectsMapTable];
    }
    return _menuItemToWindowMap;
}


#pragma mark Action Handlers


- (IBAction)showPreferencesWindow:(id)sender
{
    [self.speechTimerSettingsWindowController showWindow:sender];
}

-(IBAction)showTimerControlsWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechTimerControlWindowController updatingMenuItem:self.timerControlsMenuItem];
}

-(IBAction)showTimerDisplayWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechTimerDisplayWindowController updatingMenuItem:self.timerDisplayMenuItem];
}

-(IBAction)showSpeechHistoryWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechHistoryListWindowController updatingMenuItem:self.speechHistoryMenuItem];
}

-(IBAction)showSpeechTypesWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechConfigWindowController updatingMenuItem:self.speechTypesMenuItem];
}


- (IBAction)arrangeWindows:(id)sender
{
    BSSpeechTimerControlWindowController* timerControl = self.speechTimerControlWindowController;
    BSSpeechTimerDisplayWindowController* timerDisplay = self.speechTimerDisplayWindowController;
    NSRect timerControlFrame = [[timerControl class] defaultFrameRectForScreen:nil];
    NSRect timerDisplayFrame = [[timerDisplay class] defaultFrameRectForScreen:nil];
    
    NSTimeInterval animationDuration = [[BSUserInterfaceDefaults defaultInstance][@"arrangeWindowsInterval"] doubleValue];
    NSWindow* timerControlWindow = timerControl.window;
    NSWindow* timerDisplayWindow = timerDisplay.window;
    
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
        context.duration = animationDuration;
        context.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [context setDuration:animationDuration];
        [timerDisplayWindow.animator setFrame:timerDisplayFrame display:YES animate:YES];
        [timerControlWindow.animator setFrame:timerControlFrame display:YES animate:YES];
        [timerDisplayWindow.animator orderFront:nil];
        [timerControlWindow.animator makeKeyAndOrderFront:nil];
        
    } completionHandler:nil];
}

@end
