//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import <QuartzCore/QuartzCore.h>

#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"
#import "AppKitAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryReport.h"
#import "BSSpeechLog.h"

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"
#import "BSSpeechTimerSettingsWindowControllerOSX.h"

@interface BSSpeechTimerAppDelegateOSX() <NSWindowRestoration,NSMenuDelegate,NSUserInterfaceValidations>

@property (weak) IBOutlet NSMenu *windowMenu;
@property (weak) IBOutlet NSMenuItem *timerControlsMenuItem;
@property (weak) IBOutlet NSMenuItem *timerDisplayMenuItem;
@property (weak) IBOutlet NSMenuItem *speechHistoryMenuItem;
@property (weak) IBOutlet NSMenuItem *speechTypesMenuItem;

@property (weak) IBOutlet NSMenuItem *greenButtonMenuItem;
@property (weak) IBOutlet NSMenuItem *redButtonMenuItem;

@property (weak) IBOutlet NSMenuItem *addSpeechTypeMenuItem;
@property (weak) IBOutlet NSMenuItem *editSelectedSpeechTypeMenuItem;
@property (weak) IBOutlet NSMenuItem *deleteSelectedSpeechTypeMenuItem;
@property (nonatomic,strong,readonly) BSSpeechTimerSettingsWindowControllerOSX* speechTimerSettingsWindowController;

@property (nonatomic,strong,readonly) NSString* applicationSupportFolderName;

@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,strong,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,strong,readonly) BSSpeechConfigWindowControllerOSX* speechConfigWindowController;

@property (nonatomic,copy) NSDictionary* launchInfo;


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


-(void) setupWindowController:(NSWindowController*) ctrl restorationIdentifier:(NSString*) restorationIdentifier
{
    NSWindow* window = ctrl.window;
    if (restorationIdentifier) {
        window.restorationClass = [self class];
        window.restorable = YES;
        window.identifier = restorationIdentifier;
    }
}

-(void) menuItem:(NSMenuItem*) menuItem setSpeechTimerControlState:(BSSpeechTimerControlButtonState) state
{
    switch (state) {
        case BSSpeechTimerControlButtonStateStart:
            menuItem.title = NSLocalizedString(@"Start Timer",@"Menu Item");
            break;
        case BSSpeechTimerControlButtonStateStop:
            menuItem.title = NSLocalizedString(@"Stop Timer",@"Menu Item");
            break;
        case BSSpeechTimerControlButtonStatePause:
            menuItem.title = NSLocalizedString(@"Pause Timer",@"Menu Item");
            break;
        case BSSpeechTimerControlButtonStateResume:
            menuItem.title = NSLocalizedString(@"Resume Timer",@"Menu Item");
            break;
        case BSSpeechTimerControlButtonStateReset:
            menuItem.title = NSLocalizedString(@"Reset Timer",@"Menu Item");
            break;
        default:
            menuItem.title = @"";
            break;
    }
}

-(void) customSpeechTypesFeatureEnabled:(BOOL) enabled
{
    if (enabled) {
        self.addSpeechTypeMenuItem.title = NSLocalizedString(@"New Speech Type", @"Menu Command");
        self.editSelectedSpeechTypeMenuItem.title = NSLocalizedString(@"Edit Speech Type", @"Menu Command");
        self.deleteSelectedSpeechTypeMenuItem.title = NSLocalizedString(@"Delete Speech Type", @"Menu Command");
    } else {
        self.addSpeechTypeMenuItem.title = NSLocalizedString(@"New Speech Type (Purchase)…", @"Menu Command");
        self.editSelectedSpeechTypeMenuItem.title = NSLocalizedString(@"Edit Speech Type (Purchase)", @"Menu Command");
        self.deleteSelectedSpeechTypeMenuItem.title = NSLocalizedString(@"Delete Speech Type (Purchase)", @"Menu Command");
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
        DDLogDebug(@"Autosave success: %@",@(success));
    }];
}


-(void) updateButtonTexts:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = _speechTimerDataController.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    [self menuItem:self.greenButtonMenuItem setSpeechTimerControlState:timerLogic.greenButtonState];
    [self menuItem:self.redButtonMenuItem setSpeechTimerControlState:timerLogic.redButtonState];
}

-(void) featureValidation:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    if ([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:userInfo[BSFMFeatureIDKey]]) {
        [self customSpeechTypesFeatureEnabled:[userInfo[BSFMFeatureEnabledKey] boolValue]];
    }
}

#pragma mark NSApplicationDelegate


-(void)applicationWillFinishLaunching:(NSNotification *)notification
{
    [self applicationWillFinishLaunching];
    
    // UX defaults config
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    if (@available(macOS 10.14, *)) {
        const CGFloat darkColorAlpha = 0.1;
        
        NSColor* greenColor = [NSColor systemGreenColor];
        NSColor* greenTextColor = [greenColor colorWithSystemEffect:NSColorSystemEffectDeepPressed];
        NSColor* greenBackgroundColor = greenColor;
        NSColor* greenDarkBackgroundColor = [greenBackgroundColor colorWithAlphaComponent:darkColorAlpha];
        params[@"timerIndicatorGreenTextColor"] = greenTextColor;
        params[@"timerIndicatorGreenBackgroundColor"] = greenBackgroundColor;
        params[@"timerIndicatorDarkGreenBackgroundColor"] = greenDarkBackgroundColor;
        
        NSColor* yellowColor = [NSColor systemYellowColor];
        NSColor* yellowTextColor = [yellowColor colorWithSystemEffect:NSColorSystemEffectDeepPressed];
        NSColor* yellowBackgroundColor = yellowColor;
        NSColor* yellowDarkBackgroundColor = [yellowBackgroundColor colorWithAlphaComponent:darkColorAlpha];
        params[@"timerIndicatorYellowTextColor"] = yellowTextColor;
        params[@"timerIndicatorYellowBackgroundColor"] = yellowBackgroundColor;
        params[@"timerIndicatorDarkYellowBackgroundColor"] = yellowDarkBackgroundColor;
        
        NSColor* redColor = [NSColor systemRedColor];
        NSColor* redTextColor = [redColor colorWithSystemEffect:NSColorSystemEffectDeepPressed];
        NSColor* redBackgroundColor = redColor;
        NSColor* redDarkBackgroundColor = [redBackgroundColor colorWithAlphaComponent:darkColorAlpha];
        params[@"timerIndicatorRedTextColor"] = redTextColor;
        params[@"timerIndicatorRedBackgroundColor"] = redBackgroundColor;
        params[@"timerIndicatorDarkRedBackgroundColor"] = redDarkBackgroundColor;
    }
}


- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    [self applicationDidFinishLaunching];


    NSDictionary* userInfo = aNotification.userInfo;
    self.launchInfo = userInfo;
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(timerLogicStateChanged:) name:BSSpeechTimerLogicSpeechLogAddedNotification object:nil];
    [nc addObserver:self selector:@selector(timerLogicStateChanged:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
    [nc addObserver:self selector:@selector(timerLogicStateChanged:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:nil];
    [nc addObserver:self selector:@selector(handleShouldSave:) name:BSSpeechTimerShouldSaveNotification object:nil];
    [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
    [nc addObserver:self selector:@selector(featureValidation:) name:BSFMFeatureValidationNotification object:nil];


    if (!_speechTimerDataController) {
        _speechTimerDataController = [BSSpeechTimerDataController new];
    }

    BSSpeechTimerDataController* ctrl = _speechTimerDataController;
    int __block dataOpenTryCount = 3;
    void __block (^dataControllerOpenCompletionBlock)(BOOL) = nil;
    void (^dataControllerOpenCompletionHandler)(BOOL) = ^(BOOL success) {
        DDLogDebug(@"Open success: %@",@(success));
        if(success) {
            dataControllerOpenCompletionBlock  = nil;
            [ctrl.speechConfigLogic setupSpeechTypes];
            [ctrl.speechTimerLogic wakeUp];
            [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerDataAvailableNotification object:ctrl];
            
            if ([userInfo[NSApplicationLaunchIsDefaultLaunchKey] boolValue]) {
                [self.speechTimerControlWindowController.window makeKeyAndOrderFront:nil];
                [self.speechTimerDisplayWindowController.window orderFront:nil];
            }
        } else {
            dataOpenTryCount--;
            if (dataOpenTryCount > 0) {
                DDLogDebug(@"Retrying data open with try count: %d",(int) dataOpenTryCount);
                [ctrl openWithCompletionHandler:dataControllerOpenCompletionBlock];
            } else {
                [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconDataOpenFailOnLaunch content:nil term:nil];
                DDLogWarn(@"Error opening data file.");

                dataControllerOpenCompletionBlock  = nil;
                NSAlert* alert = [NSAlert new];
                alert.alertStyle = NSAlertStyleCritical;
                alert.messageText = NSLocalizedString(@"Data Load Failure", @"Error");
                alert.informativeText = NSLocalizedString(@"Speech Timer failed to open its data storage. If this persists, please re-install Speech Timer.", @"Data open error");
                [alert addButtonWithTitle:NSLocalizedString(@"Quit Speech Timer", @"Data open error")];
                [alert runModal];
                [[NSApplication sharedApplication] terminate:self];
            }
        };
    };
    dataControllerOpenCompletionBlock = dataControllerOpenCompletionHandler;
    [ctrl openWithCompletionHandler:dataControllerOpenCompletionBlock];
    
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionNone,^(BOOL featureValid) {
        [self customSpeechTypesFeatureEnabled:featureValid];
    });
    
    NSUserNotification* launchNotification = userInfo[NSApplicationLaunchUserNotificationKey];
    if (launchNotification) {
        NSDictionary* launchNotificationInfo = launchNotification.userInfo;
        if ([launchNotificationInfo[BSSpeechTimerRetentionMessageKey] boolValue]) {
            [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconRetentionMessageLaunch content:nil term:nil];
        }
    }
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
            if (returnCode == NSAlertSecondButtonReturn) {
                saveAndQuit();
                return;
            } else if(returnCode == NSAlertThirdButtonReturn) {
                [self.speechTimerControlWindowController.window makeKeyAndOrderFront:nil];
            }
            [app replyToApplicationShouldTerminate:NO];
        };
        if (keyWindow != self.speechTimerControlWindowController.window) {
            otherButtonMessage = NSLocalizedString(@"Show Timer Controls", @"Quit Message");
        }
        NSAlert* alert = [NSAlert new];
        alert.alertStyle = NSAlertStyleInformational;
        alert.messageText = NSLocalizedString(@"Timing in Progress", @"Quit Message");
        alert.informativeText = NSLocalizedString(@"Quitting will abandon your current timing session.", @"Quit alert");
        [alert addButtonWithTitle:NSLocalizedString(@"Keep Timing", @"Quit Alert")];
        [alert addButtonWithTitle:NSLocalizedString(@"Abandon and Quit", @"Quit Alert")];
        if(otherButtonMessage) {
            [alert addButtonWithTitle:otherButtonMessage];
        }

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
    DDLogDebug(@"handling reopen, visible windows: %@",@(flag));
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

/*
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
    return [self validateUserInterfaceItem:menuItem];
}
 */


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
        [self setupWindowController:ctrl restorationIdentifier:BSSpeechTimerDisplayWindowIdentifier];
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
        [self setupWindowController:ctrl restorationIdentifier:BSSpeechTimerControlWindowIdentifier];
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
        [self setupWindowController:ctrl restorationIdentifier:BSSpeechHistoryListWindowIdentifier];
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
        [self setupWindowController:_speechConfigWindowController restorationIdentifier:BSSpeechConfigWindowIdentifier];
    }
    return _speechConfigWindowController;
}


@synthesize applicationSupportFolderName = _applicationSupportFolderName;

-(NSString*) applicationSupportFolderName {
	if (!_applicationSupportFolderName) {
        NSError* setupError = nil;
        _applicationSupportFolderName = BSSetupApplicationSupportFolder(&setupError);
        if (setupError) {
            DDLogWarn(@"Error creating application support folder: %@",setupError);
        }
	}
	return _applicationSupportFolderName;
}


#pragma mark NSUserInterfaceValidations

- (BOOL)validateUserInterfaceItem:(id < NSValidatedUserInterfaceItem >)anItem
{
    SEL action = [anItem action];
    if (action == @selector(greenButtonPressed:) || action == @selector(redButtonPressed:)) {
        BSSpeechTimerLogic* timerLogic = _speechTimerDataController.speechTimerLogic;
        return timerLogic.speechType != nil;
    } else if(action == @selector(flagButtonPressed:)) {
        return _speechTimerDisplayWindowController.window.isVisible;
    } else if(action == @selector(mailSpeechHistory:)) {
        NSManagedObjectContext* objectContext = _speechTimerDataController.speechHistoryLogic.managedObjectContext;
        if (!objectContext) {
            return NO;
        }
        return [BSSpeechLog hasCompletedItemsInManagedObjectContext:objectContext];
    }
    return YES;
}


#pragma mark Action Handlers


-(IBAction) greenButtonPressed:(id)sender
{
    [_speechTimerDataController.speechTimerLogic greenButtonPressed:sender];
}


-(IBAction) redButtonPressed:(id) sender
{
    [_speechTimerDataController.speechTimerLogic redButtonPressed:sender];
}

-(IBAction) flagButtonPressed:(id) sender
{
    DDLogDebug(@"Flag button: %@",sender);
    BSSpeechTimerLogic* timerLogic = _speechTimerDataController.speechTimerLogic;
    if (!timerLogic) {
        return;
    }
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc postNotificationName:BSSpeechTimerShowFlagNotification object:timerLogic];
}

- (IBAction)addSpeechType:(id)sender
{
    BSSpeechConfigWindowControllerOSX* ctrl = self.speechConfigWindowController;
    [ctrl showWindow:sender];
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [ctrl addSpeechType:sender];
    }];
}


-(IBAction)mailSpeechHistory:(id)sender
{
    BSSpeechHistoryLogic* speechHistoryLogic = _speechTimerDataController.speechHistoryLogic;
    if (!speechHistoryLogic) {
        DDLogDebug(@"Empty speech history logic.");
        return;
    }

    BOOL toggledEnabled = NO;
    if ([sender respondsToSelector:@selector(setEnabled:)]) {
        [sender setEnabled:NO];
        toggledEnabled = YES;
    }
    void(^cleanup)() = ^{
        if (toggledEnabled) {
            [sender setEnabled:YES];
        }
    };
    [speechHistoryLogic generateReportWithCompletionHandler:^(BSSpeechHistoryReport *report, NSError *errorOrNil) {
        if (errorOrNil) {
            DDLogWarn(@"Error generating report: %@",errorOrNil);
            NSAlert* alert = [NSAlert alertWithError:errorOrNil];
            
            NSWindow* window = nil;
            if ([sender respondsToSelector:@selector(window)]) {
                window = [sender window];
            }
            if (!window) {
                window = [[NSApplication sharedApplication] keyWindow];
            }
            
            void(^alertCompletionHandler)(NSModalResponse) = ^(NSModalResponse returnCode) {
                cleanup();
            };
            
            if(window) {
                [alert beginSheetModalForWindow:window completionHandler:alertCompletionHandler];
            } else {
                alertCompletionHandler([alert runModal]);
            }
            
        } else {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                NSUUID* uuid = [NSUUID new];
                NSString* tempDir = [NSTemporaryDirectory() stringByAppendingPathComponent:[uuid UUIDString]];
                NSFileManager* fm = [NSFileManager new];
                [fm createDirectoryAtPath:tempDir withIntermediateDirectories:YES attributes:nil error:nil];
                
                NSString* tempFile = [tempDir stringByAppendingPathComponent:@"report.csv"];
                NSURL* tempFileURL = [NSURL fileURLWithPath:tempFile];
                NSData* csv = [report reportCSV];
                [csv writeToURL:tempFileURL atomically:NO];
                
                NSDictionary* options = [[report class] defaultOptionsForHTML];
                NSString* htmlText = [report reportHTML];
                NSData* textData = [NSData dataWithBytes:[htmlText UTF8String] length:[htmlText lengthOfBytesUsingEncoding:NSUTF8StringEncoding]];
                NSAttributedString* textAttributedString = [[NSAttributedString alloc] initWithHTML:textData options:options documentAttributes:nil];
                NSArray* recipients = [report.mailRecipients copy];
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSSharingService* mailShare = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
                    mailShare.recipients = recipients;
                    NSArray* shareItems = @[textAttributedString,tempFileURL];
                    [mailShare performWithItems:shareItems];
                    [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconExport content:@"" term:@"export-mail"];
                    cleanup();
                });
            });
        }
    }];
}

- (IBAction)showPreferencesWindow:(id)sender
{
    [self.speechTimerSettingsWindowController showWindow:sender];
}

-(IBAction)showTimerControlsWindow:(id)sender
{
    [self.speechTimerControlWindowController showWindow:sender];
}

-(IBAction)showTimerDisplayWindow:(id)sender
{
    [self.speechTimerDisplayWindowController showWindow:sender];
}

-(IBAction)showSpeechHistoryWindow:(id)sender
{
    [self.speechHistoryListWindowController showWindow:sender];
}

-(IBAction)showSpeechTypesWindow:(id)sender
{
    [self.speechConfigWindowController showWindow:sender];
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
