//
//  CoreDataAdditions.m
//  Resonate
//
//  Created by Sasmito Adibowo on 29-01-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//

#import "FoundationAdditionsMacros.h"
#import "CoreDataAdditions.h"

#if !__has_feature(objc_arc)
#error Need automatic reference counting to compile this.
#endif

NSString* const BSWillDeleteManagedObjectsNotification = @"com.basilsalad.BSWillRemoveManagedObjectsNotification";
NSString* const BSManagedObjectIDCollectionKey = @"com.basilsalad.BSManagedObjectIDCollectionKey";
NSString* const BSManagedObjectIDKey = @"com.basilsalad.BSManagedObjectIDCollectionKey";

NSString* const BSManagedObjectCollectionKey = @"com.basilsalad.BSManagedObjectCollectionKey";
NSString* const BSManagedObjectContextKey = @"com.basilsalad.BSManagedObjectContextKey";



@implementation NSManagedObject (CoreDataAdditions)

+(NSArray*) objectsWithIDs:(id<NSFastEnumeration>) objectIDs orderedBy:(NSArray*) sortDescriptors inManagedObjectContext:(NSManagedObjectContext*) context;
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.sortDescriptors = sortDescriptors;
    fetch.entity = [self entityInManagedObjectContext:context];
    fetch.predicate = [NSPredicate predicateWithFormat:@"self in %@",objectIDs];
    NSError* fetchError = nil;
    NSArray* result = [context executeFetchRequest:fetch error:&fetchError];
    if (fetchError) {
        BSErrorLog(@"Error fetching data: %@",fetchError);
    }
    return result;
}


+(instancetype) objectWithKeyPath:(NSString*) attribute equalsToInt64:(int64_t) value inManagedObjectContext:(NSManagedObjectContext*) context
{
    NSFetchRequest* fetch  = [NSFetchRequest new];
    fetch.entity = [self entityInManagedObjectContext:context];
    fetch.fetchLimit = 1;
    fetch.predicate = [NSPredicate predicateWithFormat:@"%K == %qd",attribute,value];
    NSError* fetchError = nil;
    NSArray* result = [context executeFetchRequest:fetch error:&fetchError];
    if (fetchError) {
        BSErrorLog(@"Error fetching entity having %@ == %qd error is: %@",attribute,value,fetchError);
        return nil;
    }
    return [result lastObject];
}


+(instancetype) objectWithKeyPath:(NSString*) attribute equalsToObject:(id) value inManagedObjectContext:(NSManagedObjectContext*) context
{
    NSFetchRequest* fetch  = [NSFetchRequest new];
    fetch.entity = [self entityInManagedObjectContext:context];
    fetch.fetchLimit = 1;
    fetch.predicate = [NSPredicate predicateWithFormat:@"%K == %@",attribute,value];
    NSError* fetchError = nil;
    NSArray* result = [context executeFetchRequest:fetch error:&fetchError];
    if (fetchError) {
        BSErrorLog(@"Error fetching entity having %@ == %@ error is: %@",attribute,value,fetchError);
        return nil;
    }
    return [result lastObject];
}


+(instancetype) objectMatchingPredicate:(NSPredicate*) predicate inManagedObjectContext:(NSManagedObjectContext*) context
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.entity = [self entityInManagedObjectContext:context];
    fetch.fetchLimit = 1;
    fetch.predicate = predicate;
    NSError* fetchError = nil;
    NSArray* result = [context executeFetchRequest:fetch error:&fetchError];
    if (fetchError) {
        BSErrorLog(@"Error fetching object with predicate: %@ error is: %@",predicate,fetchError);
    }
    return [result lastObject];

}


+(NSPredicate*) cleanupPredicateForCutoffDate:(NSDate*) cutoffDate
{
    return nil;
}


+(void) cleanupInManagedObjectContext:(NSManagedObjectContext*) objectContext cutOffDate:(NSDate*) cutoffDate
{
    NSPredicate* cleanupPredicate = [self cleanupPredicateForCutoffDate:cutoffDate];
    if (!cleanupPredicate) {
        BSDebugLog(@"Class %@ has empty cleanup predicate.",self);
        return;
    }
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.entity = [self entityInManagedObjectContext:objectContext];
    fetch.predicate = cleanupPredicate;
    NSArray* results = [objectContext executeFetchRequest:fetch error:nil];
    for (NSManagedObject* obj in results) {
        if ([obj isFault]) {
            // only remove faults so that we don't accidentally remove pending objects.
            [objectContext deleteObject:obj];
        }
    }
}



@end

//--- 

@implementation NSManagedObject (GeneratedMethods)

+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_

{
    NSAssert(NO, @"subclasses should implement entityInManagedObjectContext:");
    return nil;
}

@end

// ---

@implementation NSManagedObjectContext (CoreDataAdditions)

-(NSManagedObject*) managedObjectForURIRepresentation:(NSURL*) url error:(NSError**) error
{
    if (url) {
        NSManagedObjectID* objectID = [self.persistentStoreCoordinator managedObjectIDForURIRepresentation:url];
        if (objectID) {
            return [self existingObjectWithID:objectID error:error];
        }
    }
    return nil;
}


// TODO: create unit test for this.

-(NSMutableArray*) existingObjectsOfClass:(Class) objClass inCollection:(id<NSFastEnumeration>) objCollection
{
    NSEntityDescription* entity = [objClass entityInManagedObjectContext:self];
    if (!entity) {
        return nil;
    }
    NSMutableArray* result = nil;
    for (id obj in objCollection) {
        NSManagedObject* existingObj = nil;
        if([obj isKindOfClass:[NSManagedObjectID class]]) {
            if ([entity isEqual:[obj entity]]) {
                NSManagedObject* managedObject = [self existingObjectWithID:obj error:nil];
                if (managedObject) {
                    existingObj = managedObject;
                }
            }
        } else if ([obj isKindOfClass:objClass]) {
            NSManagedObject* managedObject = obj;
            if (managedObject.managedObjectContext != self) {
                existingObj = [self existingObjectWithID:[managedObject objectID] error:nil];
            } else {
                existingObj = managedObject;
            }
        }
        
        if (existingObj) {
            if (!result) {
                result = [(id)objCollection respondsToSelector:@selector(count)] ?  [NSMutableArray arrayWithCapacity:[(id) objCollection count]] : [NSMutableArray new];
            }
            [result addObject:existingObj];
        }
    }
    return result;
}

@end
