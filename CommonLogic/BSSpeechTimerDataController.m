//
//  BSSpeechTimerDataController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//

#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"

#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechHistoryLogic.h"
#import "BSUserInterfaceDefaults.h"


@interface BSSpeechTimerDataController ()


@property (nonatomic,strong,readwrite) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readwrite) BSSpeechHistoryLogic* speechHistoryLogic;
@property (nonatomic,strong,readwrite) BSSpeechConfigLogic* speechConfigLogic;


@end

@implementation BSSpeechTimerDataController

+(NSString*) filePackageName { return @"SpeechTimer.data"; }


-(BSSpeechTimerLogic*) newSpeechTimerLogic;
{
    BSSpeechTimerLogic* obj = [BSSpeechTimerLogic new];
    obj.managedObjectContext = self.managedObjectContext;
    return obj;
    
}

-(BSSpeechHistoryLogic*) newSpeechHistoryLogic;
{
    BSSpeechHistoryLogic* obj = [BSSpeechHistoryLogic new];
    obj.managedObjectContext = self.managedObjectContext;
    return obj;
}

-(BSSpeechConfigLogic*) newSpeechConfigLogic;
{
    BSSpeechConfigLogic* obj = [BSSpeechConfigLogic new];
    obj.managedObjectContext = self.managedObjectContext;
    return obj;
}


#pragma mark BSCoreDataController

+(BOOL)usesUbiquitousStorage
{
    // use iCloud only for <= macOS 10.12 and iOS <= 11 because it is deprecated afterwards
    if(@available(iOS 11, macOS 10.13, *)) {
        return NO;
    } else {
        return YES;
    }
}


-(BOOL)configurePersistentStoreCoordinatorForURL:(NSURL *)storeURL ofType:(NSString *)fileType modelConfiguration:(NSString *)configuration storeOptions:(NSDictionary *)storeOptions error:(NSError *__autoreleasing *)error
{
    NSMutableDictionary* mutableOptions = [NSMutableDictionary dictionaryWithDictionary:storeOptions];
    if ([[self class] usesUbiquitousStorage]) {
        // Core Data on iCloud is deprecated without replacement.
        // ref: https://forums.developer.apple.com/thread/48869
        mutableOptions[NSPersistentStoreUbiquitousContentNameKey] = @"Default";
        mutableOptions[NSPersistentStoreUbiquitousContainerIdentifierKey] = BSSpeechTimerCommonUbiquityContainerIdentifier;        
    }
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

@synthesize speechConfigLogic = _speechConfigLogic;

-(BSSpeechConfigLogic *)speechConfigLogic
{
    if (!_speechConfigLogic) {
        _speechConfigLogic = [BSSpeechConfigLogic new];
        _speechConfigLogic.managedObjectContext = self.managedObjectContext;
    }
    return _speechConfigLogic;
}


#pragma mark NSCoding


-(void)encodeWithCoder:(NSCoder *)coder
{
    [super encodeWithCoder:coder];
    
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


- (id)initWithCoder:(NSCoder *)coder
{
    self = [super initWithCoder:coder];
    if (!self) {
        return nil;
    }
    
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
    
    return self;
}




@end
