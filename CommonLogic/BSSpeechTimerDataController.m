//
//  BSSpeechTimerDataController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//

#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechHistoryLogic.h"
#import "BSUserInterfaceDefaults.h"

#if !TARGET_OS_IPHONE
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"
#endif

NSString* const BSSpeechTimerCommonUbiquityContainerIdentifier = @"F3VP86DSRS.com.arcle.iphone.speechtimer.free";

@interface BSSpeechTimerDataController ()

@property (nonatomic,strong,readonly) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readonly) BSSpeechHistoryLogic* speechHistoryLogic;


@end

@implementation BSSpeechTimerDataController

+(NSString*) filePackageName { return @"SpeechTimer.data"; }




#pragma mark BSCoreDataController

+(BOOL)usesUbiquitousStorage { return YES; }


-(BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError *__autoreleasing *)error
{
    NSMutableDictionary* mutableOptions = [NSMutableDictionary dictionaryWithDictionary:storeOptions];
    mutableOptions[NSPersistentStoreUbiquitousContentNameKey] = @"Default";
    mutableOptions[NSMigratePersistentStoresAutomaticallyOption] = @YES;
    mutableOptions[NSInferMappingModelAutomaticallyOption] = @YES;
    return [super configurePersistentStoreCoordinatorForURL:storeURL ofType:fileType modelConfiguration:configuration storeOptions:mutableOptions error:error];
}

-(void) setupInitialDataInManagedObjectContext:(NSManagedObjectContext *)objectContext
{
    // TODO: check iCloud's Key-Value store and check that the file isn't empty.
    NSURL* filePath = [[NSBundle mainBundle] URLForResource:@"Preload" withExtension:@"plist"];
    NSDictionary* preloadDict = [NSDictionary dictionaryWithContentsOfURL:filePath];
    NSDictionary* entities = preloadDict[@"entities"];
    [entities enumerateKeysAndObjectsUsingBlock:^(NSString* entityName, NSDictionary* entitySpec, BOOL *stop) {
        Class entityClass = NSClassFromString([[NSEntityDescription entityForName:entityName inManagedObjectContext:objectContext] managedObjectClassName]);
        NSString* matchKey = entitySpec[@"matchKeyName"];
        NSArray* recordArray = entitySpec[@"values"];
        for (NSDictionary* entityRecord in recordArray) {
            if(matchKey) {
                id matchValue = entityRecord[matchKey];
                if (matchValue) {
                    NSManagedObject* existingObj = [entityClass objectWithKeyPath:matchKey equalsToObject:matchValue inManagedObjectContext:objectContext];
                    if(existingObj) {
                        continue; // already exists, don't pre-populate
                    }
                }
            }
            
            NSManagedObject* obj = [NSEntityDescription insertNewObjectForEntityForName:entityName inManagedObjectContext:objectContext];
            [entityRecord enumerateKeysAndObjectsUsingBlock:^(NSString* attribute, id value, BOOL *stop) {
                [obj setValue:value forKey:attribute];
            }];
        }
    }];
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


#pragma mark Property Access

@synthesize speechTimerDisplayWindowController = _speechTimerDisplayWindowController;

-(BSSpeechTimerDisplayWindowController *)speechTimerDisplayWindowController
{
    if (!_speechTimerDisplayWindowController) {
    	BSSpeechTimerDisplayWindowController* ctrl = [BSSpeechTimerDisplayWindowController new];
        ctrl.speechTimerLogic = self.speechTimerLogic;
        _speechTimerDisplayWindowController  = ctrl;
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
    }
    return _speechHistoryListWindowController;
}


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


@end


SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerDataController)
