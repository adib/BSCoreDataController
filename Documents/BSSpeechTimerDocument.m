//
//  BSSpeechTimerDocumentIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//

#import <CoreData/CoreData.h>
#import "FoundationAdditions.h"
#import "BSSpeechTimerDocument.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechHistoryLogic.h"

#if !TARGET_OS_IPHONE
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"

#endif //!TARGET_OS_IPHONE

NSString* const BSSpeechTimerDocumentCommonUbiquityContainerIdentifier = @"F3VP86DSRS.com.arcle.iphone.speechtimer.free";

@interface BSSpeechTimerDocument ()


#if !TARGET_OS_IPHONE
@property (nonatomic,strong,readonly) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readonly) BSSpeechHistoryLogic* speechHistoryLogic;

#endif //!TARGET_OS_IPHONE

@end

@implementation BSSpeechTimerDocument

#if !TARGET_OS_IPHONE

+(NSString*) storeContentName
{
    return @"StoreContent.nosync";
}

#endif

+(NSString*) defaultFileName
{
    return @"Default.speechTimer";
}

+ (BOOL) isUbiquitous { return YES; }

-(void) prepopulate
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    
    NSURL* filePath = [[NSBundle mainBundle] URLForResource:@"Preload" withExtension:@"plist"];
    NSDictionary* preloadDict = [NSDictionary dictionaryWithContentsOfURL:filePath];
    [preloadDict enumerateKeysAndObjectsUsingBlock:^(NSString* entityName, NSArray* recordArray, BOOL *stop) {
        for (NSDictionary* entityRecord in recordArray) {
            NSManagedObject* obj = [NSEntityDescription insertNewObjectForEntityForName:entityName inManagedObjectContext:objectContext];
            [entityRecord enumerateKeysAndObjectsUsingBlock:^(NSString* attribute, id value, BOOL *stop) {
                [obj setValue:value forKey:attribute];
            }];
        }
    }];
}

#pragma mark Notifications
#pragma mark NSObject


#pragma mark Overridden Document methods

- (BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError **)error
{
    // TODO
    BSDebugLog(@"configuring store URL: %@",storeURL);
    // this is called in a background thread, so it's OK to call iCloud stuff
    // WWDC 2013 Session 207 time 18:33
    
    
#if !TARGET_OS_IPHONE
    
    NSMutableDictionary* mutableOptions = [NSMutableDictionary dictionaryWithDictionary:storeOptions];
    //mutableOptions[NSPersistentStoreUbiquitousContentURLKey] = @"AutoCreated";
    mutableOptions[NSPersistentStoreUbiquitousContentNameKey] = @"Default-Sync";
    mutableOptions[NSMigratePersistentStoresAutomaticallyOption] = @YES;
    mutableOptions[NSInferMappingModelAutomaticallyOption] = @YES;
     
    storeOptions = mutableOptions;
     
#endif
    BOOL success = [super configurePersistentStoreCoordinatorForURL:storeURL ofType:fileType modelConfiguration:configuration storeOptions:storeOptions error:error];
    if (success) {
    }
    return success;
}

// OS X specific overridden methods
#if !TARGET_OS_IPHONE

-(void)makeWindowControllers
{
    NSWindowController* timerDisplayWindowController = self.speechTimerDisplayWindowController;
    NSWindowController* timerControlWindowController = self.speechTimerControlWindowController;
    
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
    [timerDisplayWindowController showWindow:nil];
    [timerControlWindowController showWindow:nil];

    
    // TODO
    //BSSpeechTimerControlWindowController* controlCtrl =
    //[self speechTimerControlWindowController];
}

#endif // !TARGET_OS_IPHONE



#pragma mark - OS X Only

#if !TARGET_OS_IPHONE

#pragma mark NSDocument only

- (BOOL)checkAutosavingSafetyAndReturnError:(NSError **)outError
{
    // get around "document locked" problem.
    return YES;
}

#pragma mark BSManagedDocument


#pragma mark Property Access

@synthesize speechTimerDisplayWindowController = _speechTimerDisplayWindowController;

-(BSSpeechTimerDisplayWindowController *)speechTimerDisplayWindowController
{
    if (!_speechTimerDisplayWindowController) {
    	BSSpeechTimerDisplayWindowController* ctrl = [BSSpeechTimerDisplayWindowController new];
        ctrl.speechTimerLogic = self.speechTimerLogic;
        _speechTimerDisplayWindowController  = ctrl;
        [self addWindowController:ctrl];
    }
    return _speechTimerDisplayWindowController;
}


@synthesize speechTimerControlWindowController = _speechTimerControlWindowController;

-(BSSpeechTimerControlWindowController *)speechTimerControlWindowController
{
    if (!_speechTimerControlWindowController) {
    	BSSpeechTimerControlWindowController* ctrl = [BSSpeechTimerControlWindowController new];
        ctrl.speechTimerLogic = self.speechTimerLogic;
        _speechTimerControlWindowController = ctrl;
        [self addWindowController:ctrl];
    }
    return _speechTimerControlWindowController;
}


@synthesize speechHistoryListWindowController = _speechHistoryListWindowController;

-(BSSpeechHistoryListWindowControllerOSX *)speechHistoryListWindowController
{
    if (!_speechHistoryListWindowController) {
    	BSSpeechHistoryListWindowControllerOSX* ctrl = [BSSpeechHistoryListWindowControllerOSX new];
        ctrl.speechHistoryLogic = self.speechHistoryLogic;
        _speechHistoryListWindowController = ctrl;
        [self addWindowController:ctrl];
    }
    return _speechHistoryListWindowController;
}

@synthesize speechConfigViewController = _speechConfigViewController;

-(BSSpeechConfigWindowControllerOSX *)speechConfigViewController
{
    if (!_speechConfigViewController) {
    	BSSpeechConfigWindowControllerOSX* ctrl = [BSSpeechConfigWindowControllerOSX new];
        _speechConfigViewController =  ctrl;
        [self addWindowController:ctrl];
    }
    return _speechConfigViewController;
}

@synthesize speechTimerLogic = _speechTimerLogic;

-(BSSpeechTimerLogic *)speechTimerLogic
{
    if (!_speechTimerLogic) {
        _speechTimerLogic = [BSSpeechTimerLogic new];
        _speechTimerLogic.managedObjectContext = self.managedObjectContext;
    }
    return _speechTimerLogic;
}

@synthesize speechHistoryLogic = _speechHistoryLogic;

-(BSSpeechHistoryLogic *)speechHistoryLogic
{
    if (!_speechHistoryLogic) {
        _speechHistoryLogic = [BSSpeechHistoryLogic new];
        _speechHistoryLogic.managedObjectContext = self.managedObjectContext;
    }
    return _speechHistoryLogic;
}


#pragma mark Action Handler Utilities

-(void) actionSender:(id) sender toggleWindowController:(NSWindowController*) ctrl
{
    NSWindow* window = ctrl.window;
    if (window.isVisible) {
        [window orderOut:sender];
        if ([sender respondsToSelector:@selector(setState:)]) {
            [sender setState:NSOffState];
        }
    } else {
        [ctrl showWindow:sender];
        if ([sender respondsToSelector:@selector(setState:)]) {
            [sender setState:NSOnState];
        }
    }
}

#pragma mark Command Handlers



-(IBAction)showTimerControlsWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechTimerControlWindowController];
}


-(IBAction)showTimerDisplayWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechTimerDisplayWindowController];
}


-(IBAction)showSpeechHistoryWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechHistoryListWindowController];
}


-(IBAction)showSpeechTypesWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechConfigViewController];
}


#endif //!TARGET_OS_IPHONE


@end
