//
//  BSSpeechConfigLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 04-08-13.
//
//
#import "CoreDataAdditions.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechType.h"
#import "BSSpeechConfigLogic.h"

NSString* const BSSpeechConfigLogicReloadSpeechTypesNotification = @"BSSpeechConfigLogicReloadSpeechTypesNotification";

NSString* const BSSpeechConfigLogicInsertedSpeechTypesKey = @"BSSpeechConfigLogicInsertedSpeechTypesKey";
NSString* const BSSpeechConfigLogicUpdatedSpeechTypesKey = @"BSSpeechConfigLogicUpdatedSpeechTypesKey";
NSString* const BSSpeechConfigLogicDeletedSpeechTypesKey = @"BSSpeechConfigLogicDeletedSpeechTypesKey";

NSString* const BSSpeechConfigSetupCompletedForAccountKey = @"BSSpeechConfigSetupCompletedForAccountKey";

@interface BSSpeechConfigLogic()

@property (nonatomic,strong,readonly) NSMutableSet* addedObjects;


@end


@implementation BSSpeechConfigLogic {
    NSMutableSet* _addedObjects;
    NSMutableDictionary* _reloadNotificationUserInfo;
}

-(instancetype) initWithAnalytics:(id<BSSpeechConfigLogicAnalytics>) analytics;
{
    if (self = [super init]) {
        _analytics = analytics;
    }
    return self;
}

-(NSPredicate*) createFilterPredicate
{
    if (_addedObjects.count > 0) {
        return [NSPredicate predicateWithFormat:@"NOT (SELF IN %@)",_addedObjects];
    } else {
        return [NSPredicate predicateWithFormat:@"TRUEPREDICATE"];
    }
}


-(void) setupSpeechTypes
{
    NSManagedObjectContext* managedObjectContext = self.managedObjectContext;
    if (managedObjectContext.persistentStoreCoordinator.persistentStores.count == 0) {
        return;
    }
    
    // first check user defaults and see whether we've done preloading yet.
    id < NSObject, NSCopying, NSCoding > ubiquityIdentityToken = [[NSFileManager defaultManager] ubiquityIdentityToken];
    if (!ubiquityIdentityToken) {
        // don't use [NSNull null] as it can't be stored inside a property list.
        ubiquityIdentityToken = @NO;
    }
    
    // if we don't have any speech types, just create some.
    BSSpeechType* existing = [BSSpeechType objectMatchingPredicate:[self createFilterPredicate] inManagedObjectContext:managedObjectContext];
    
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    NSArray* setupCompletion = [userDefaults objectForKey:BSSpeechConfigSetupCompletedForAccountKey];
    if (existing && [setupCompletion containsObject:ubiquityIdentityToken]) {
        return;
    }
    
    
    // If there aren't any preexisting, we insert the whole set.
    NSURL* filePath = [[NSBundle mainBundle] URLForResource:@"Preload" withExtension:@"plist"];
    NSDictionary* preloadDict = [NSDictionary dictionaryWithContentsOfURL:filePath];
    NSDictionary* entities = preloadDict[@"entities"];
    [entities enumerateKeysAndObjectsUsingBlock:^(NSString* entityName, NSDictionary* entitySpec, BOOL *stop) {
        Class entityClass = NSClassFromString([[NSEntityDescription entityForName:entityName inManagedObjectContext:managedObjectContext] managedObjectClassName]);
        NSString* matchKey = entitySpec[@"matchKeyName"];
        NSArray* recordArray = entitySpec[@"values"];
        for (NSDictionary* entityRecord in recordArray) {
            if(matchKey) {
                id matchValue = entityRecord[matchKey];
                if (matchValue) {
                    NSManagedObject* existingObj = [entityClass objectWithKeyPath:matchKey equalsToObject:matchValue inManagedObjectContext:managedObjectContext];
                    if(existingObj) {
                        continue; // already exists, don't pre-populate
                    }
                }
            }
            
            NSManagedObject* obj = [NSEntityDescription insertNewObjectForEntityForName:entityName inManagedObjectContext:managedObjectContext];
            if (obj) {
                if (!self->_addedObjects) {
                    self->_addedObjects = [NSMutableSet new];
                }
                [self->_addedObjects addObject:obj];
                [entityRecord enumerateKeysAndObjectsUsingBlock:^(NSString* attribute, id value, BOOL *stop) {
                    [obj setPrimitiveValue:value forKey:attribute];
                }];
            }
        }
    }];
    
    // mark setup completion
    NSMutableArray* setupCompletionMark = [NSMutableArray arrayWithArray:setupCompletion];
    [setupCompletionMark addObject:ubiquityIdentityToken];
    [userDefaults setObject:setupCompletionMark forKey:BSSpeechConfigSetupCompletedForAccountKey];
}


-(void) cleanupSpeechTypes
{
    NSManagedObjectContext* managedObjectContext = self.managedObjectContext;
    if (managedObjectContext.persistentStoreCoordinator.persistentStores.count == 0) {
        return;
    }

    static NSArray* sortDescriptors;
    static NSPredicate* predicate;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sortDescriptors = @[
            [NSSortDescriptor sortDescriptorWithKey:BSSpeechTimerModelAttributes.speechTypeName ascending:YES],
            [NSSortDescriptor sortDescriptorWithKey:BSSpeechTypeAttributes.createDate ascending:YES]
        ];
        predicate  = [NSPredicate predicateWithFormat:@"createDate != nil && updateDate == nil"];
    });
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.predicate = predicate;
    fetch.sortDescriptors = sortDescriptors;
    fetch.entity = [BSSpeechType entityInManagedObjectContext:managedObjectContext];
    
    BSSpeechType* lastOne = nil;
    NSMutableSet* objectsToDelete = nil;
    NSArray* result = [managedObjectContext executeFetchRequest:fetch error:nil];
    for (BSSpeechType* current in result) {
        if (lastOne) {
            if (lastOne != current
                && [lastOne.speechTypeName isEqualToString:current.speechTypeName]
                && [lastOne.timeMarkGreen isEqual:current.timeMarkGreen]
                && [lastOne.timeMarkYellow isEqual:current.timeMarkYellow]
                && [lastOne.timeMarkRed isEqual:current.timeMarkRed]
                && [lastOne.timeMarkBlink isEqual:current.timeMarkBlink]
                && [lastOne.timeMarkStop isEqual:current.timeMarkStop]) {
                // we found a newer one with exactly the content. Let's delete this one.
                if (!objectsToDelete) {
                    objectsToDelete = [NSMutableSet new];
                }
                [objectsToDelete addObject:lastOne];
            }
        }
        lastOne = current;
    }
    
    if (objectsToDelete) {
        for (NSManagedObject* obj in objectsToDelete) {
            [managedObjectContext deleteObject:obj];
        }
        if (!_reloadNotificationUserInfo) {
            _reloadNotificationUserInfo = [NSMutableDictionary new];
        }
        NSMutableSet* existingDeletedObjects = _reloadNotificationUserInfo[BSSpeechConfigLogicDeletedSpeechTypesKey];
        if (existingDeletedObjects) {
            [existingDeletedObjects unionSet:objectsToDelete];
        } else {
            _reloadNotificationUserInfo[BSSpeechConfigLogicDeletedSpeechTypesKey] = objectsToDelete;
        }
    }
}


-(void) notifyReloadIfNeeded
{
    if (!_reloadNotificationUserInfo) {
        return;
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechConfigLogicReloadSpeechTypesNotification object:self userInfo:_reloadNotificationUserInfo];
    _reloadNotificationUserInfo = nil;
}

#pragma mark Notification Handlers

-(void) didMergeFromUbiquituousContentChanges:(NSNotification*) notification
{
    NSManagedObjectContext* managedObjectContext = self.managedObjectContext;
    if ([notification.object managedObjectContext] != managedObjectContext) {
        return;
    }
    [self cleanupSpeechTypes];
    
    // filter the merge notification for speech type objects and raise notification if necessary.
    NSDictionary* sourceUserInfo = notification.userInfo;
    void (^checkMergedObjects)(NSString* sourceKey,NSString* targetKey) = ^(NSString* sourceKey,NSString* targetKey) {
        NSArray* results = [managedObjectContext existingObjectsOfClass:[BSSpeechType class] inCollection:sourceUserInfo[sourceKey]];
        if (results) {
            if (!self->_reloadNotificationUserInfo) {
                self->_reloadNotificationUserInfo = [NSMutableDictionary new];
            }
            NSMutableSet* existingSet = self->_reloadNotificationUserInfo[targetKey];
            if (!existingSet) {
                existingSet = [NSMutableSet new];
                self->_reloadNotificationUserInfo[targetKey] = existingSet;
            }
            [existingSet addObjectsFromArray:results];
        }
    };
    checkMergedObjects(NSInsertedObjectsKey,BSSpeechConfigLogicInsertedSpeechTypesKey);
    checkMergedObjects(NSUpdatedObjectsKey,BSSpeechConfigLogicUpdatedSpeechTypesKey);
    checkMergedObjects(NSDeletedObjectsKey,BSSpeechConfigLogicDeletedSpeechTypesKey);
    
    [self notifyReloadIfNeeded];
}


-(void) storesWillChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    // TODO: do we really need to do anything here?
}


-(void) storesDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    NSNumber* transitionType = notification.userInfo[NSPersistentStoreUbiquitousTransitionTypeKey];
    switch ([transitionType unsignedIntegerValue]) {
        case NSPersistentStoreUbiquitousTransitionTypeAccountAdded:
            [self setupSpeechTypes];
            [self cleanupSpeechTypes];
            break;
        default:
            [self cleanupSpeechTypes];
            break;
    }
    
    if (transitionType) {
        // iCloud transition - force reload
        if (!_reloadNotificationUserInfo) {
            _reloadNotificationUserInfo = [NSMutableDictionary new];
        }
        _reloadNotificationUserInfo[NSPersistentStoreUbiquitousTransitionTypeKey] = transitionType;
    }
    [self notifyReloadIfNeeded];
}

#pragma mark NSObject

-(id)init
{
    if ((self = [super init])) {
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(didMergeFromUbiquituousContentChanges:) name:BSCoreDataControllerDidMergeFromUbiquitousContentChanges object:nil];
        [nc addObserver:self selector:@selector(storesWillChange:) name:BSCoreDataControllerStoresWillChangeNotification object:nil];
        [nc addObserver:self selector:@selector(storesDidChange:) name:BSCoreDataControllerStoresDidChangeNotification object:nil];
    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark Property Access

@synthesize analytics = _analytics;

#pragma mark State Restoration



@end

