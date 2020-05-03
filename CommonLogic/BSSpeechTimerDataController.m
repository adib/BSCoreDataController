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


#pragma mark NSCoding


-(void)encodeWithCoder:(NSCoder *)coder
{
    [super encodeWithCoder:coder];
    
}


- (id)initWithCoder:(NSCoder *)coder
{
    self = [super initWithCoder:coder];
    if (!self) {
        return nil;
    }
    
 
    
    return self;
}




@end
