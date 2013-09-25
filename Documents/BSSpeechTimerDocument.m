//
//  BSSpeechTimerDocumentIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//

#import <CoreData/CoreData.h>

#import "BSSpeechTimerDocument.h"

#import "BSSpeechTimerLogic.h"

#if !TARGET_OS_IPHONE
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"
#endif //!TARGET_OS_IPHONE

@interface BSSpeechTimerDocument ()


#if !TARGET_OS_IPHONE
@property (nonatomic,strong,readonly) BSSpeechTimerLogic* speechTimerLogic;
#endif //!TARGET_OS_IPHONE

@end

@implementation BSSpeechTimerDocument

+(NSString*) defaultFileName
{
    return @"Default.speechTimer";
}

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

#pragma mark Overridden Document methods

// OS X specific overridden methods
#if !TARGET_OS_IPHONE

-(void)makeWindowControllers
{
    // TODO
    //BSSpeechTimerControlWindowController* controlCtrl =
    //[self speechTimerControlWindowController];
}

#endif // !TARGET_OS_IPHONE



#pragma mark - Property Access

#pragma mark OS X only properties

#if !TARGET_OS_IPHONE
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

#endif //!TARGET_OS_IPHONE


@end
