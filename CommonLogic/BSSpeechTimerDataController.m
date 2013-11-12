//
//  BSSpeechTimerDataController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//

#import "BSSpeechTimerDataController.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechConfigWindowControllerOSX.h"

@interface BSSpeechTimerDataController ()

@property (nonatomic,strong,readonly) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readonly) BSSpeechHistoryLogic* speechHistoryLogic;

@property (nonatomic,strong,readonly) BSSpeechConfigWindowControllerOSX* speechConfigWindowController;

@end

@implementation BSSpeechTimerDataController

+(NSString*) filePackageName { return @"SpeechTimer.data"; }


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


#pragma mark BSCoreDataController

+(BOOL)usesUbiquitousStorage { return YES; }


-(BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError *__autoreleasing *)error
{
    NSMutableDictionary* mutableOptions = [NSMutableDictionary dictionaryWithDictionary:storeOptions];
    mutableOptions[NSPersistentStoreUbiquitousContentNameKey] = @"Default-Sync";
    mutableOptions[NSMigratePersistentStoresAutomaticallyOption] = @YES;
    mutableOptions[NSInferMappingModelAutomaticallyOption] = @YES;
    return [super configurePersistentStoreCoordinatorForURL:storeURL ofType:fileType modelConfiguration:configuration storeOptions:mutableOptions error:error];
}


#pragma mark Property Access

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

#pragma mark - OS X Only

#if !TARGET_OS_IPHONE

#pragma mark Property Access

@synthesize speechConfigWindowController = _speechConfigWindowController;

-(BSSpeechConfigWindowControllerOSX *)speechConfigWindowController
{
    if (!_speechConfigWindowController) {
        _speechConfigWindowController= [BSSpeechConfigWindowControllerOSX new];
        _speechConfigWindowController.managedObjectContext = self.managedObjectContext;
    }
    return _speechConfigWindowController;
}

#endif //!TARGET_OS_IPHONE

#pragma mark Action Handlers

-(IBAction)showSpeechTypesWindow:(id)sender
{
    [self actionSender:sender toggleWindowController:self.speechConfigWindowController];
}

@end


SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerDataController)
