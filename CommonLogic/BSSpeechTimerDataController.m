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
#else
#import "BSSpeechTimerViewController_Pad.h"
#import "BSSpeechTimerViewController_Phone.h"
#import "BSSpeechConfigViewController_Pad.h"
#import "BSSpeechConfigViewController_Phone.h"
#import "BSSpeechHistoryListViewController_Pad.h"
#import "BSSpeechHistoryListViewController_Phone.h"

#endif

NSString* const BSSpeechTimerCommonUbiquityContainerIdentifier = @"F3VP86DSRS.com.arcle.iphone.speechtimer.free";

@interface BSSpeechTimerDataController ()


@property (nonatomic,strong,readwrite) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readwrite) BSSpeechHistoryLogic* speechHistoryLogic;
@property (nonatomic,strong,readwrite) BSSpeechConfigLogic* speechConfigLogic;


@end

@implementation BSSpeechTimerDataController

+(NSString*) filePackageName { return @"SpeechTimer.data"; }



#pragma mark BSCoreDataController

+(BOOL)usesUbiquitousStorage
{
    // TODO: check user defaults if we're using iCloud
    return YES;
}


-(BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError *__autoreleasing *)error
{
    NSMutableDictionary* mutableOptions = [NSMutableDictionary dictionaryWithDictionary:storeOptions];
    if ([[self class] usesUbiquitousStorage]) {
        mutableOptions[NSPersistentStoreUbiquitousContentNameKey] = @"Default";
        mutableOptions[NSPersistentStoreUbiquitousContainerIdentifierKey] = BSSpeechTimerCommonUbiquityContainerIdentifier;        
    }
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

@synthesize speechConfigLogic = _speechConfigLogic;

-(BSSpeechConfigLogic *)speechConfigLogic
{
    if (!_speechConfigLogic) {
        _speechConfigLogic = [BSSpeechConfigLogic new];
        _speechConfigLogic.managedObjectContext = self.managedObjectContext;
    }
    return _speechConfigLogic;
}

#pragma mark State Restoration

#if TARGET_OS_IPHONE

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    if (_speechTimerLogic) {
        [coder encodeObject:_speechTimerLogic forKey:@"speechTimerLogic"];
    }
    if (_speechConfigLogic) {
        [coder encodeObject:_speechConfigLogic forKey:@"speechConfigLogic"];
    }
    if (_speechHistoryLogic) {
        [coder encodeObject:_speechHistoryLogic forKey:@"speechHistoryLogic"];
    }
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    BSSpeechTimerLogic* timerLogic = [coder decodeObjectForKey:@"speechTimerLogic"];
    if (timerLogic) {
        timerLogic.managedObjectContext = objectContext;
        _speechTimerLogic = timerLogic;
    }
    BSSpeechHistoryLogic* historyLogic = [coder decodeObjectForKey:@"speechHistoryLogic"];
    if (historyLogic) {
        historyLogic.managedObjectContext = objectContext;
        _speechHistoryLogic = historyLogic;
    }
    BSSpeechConfigLogic* configLogic = [coder decodeObjectForKey:@"speechConfigLogic"];
    if (configLogic) {
        configLogic.managedObjectContext = objectContext;
        _speechConfigLogic = configLogic;
    }
}

#endif // TARGET_OS_IPHONE



@end
