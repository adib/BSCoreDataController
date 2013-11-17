//
//  CoreDataAdditions.h
//  Resonate
//
//  Created by Sasmito Adibowo on 29-01-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@interface NSManagedObject (CoreDataAdditions)

+(NSArray*) objectsWithIDs:(id<NSFastEnumeration>) objectIDs orderedBy:(NSArray*) sortDescriptors inManagedObjectContext:(NSManagedObjectContext*) context;

+(instancetype) objectWithKeyPath:(NSString*) attribute equalsToInt64:(int64_t) value inManagedObjectContext:(NSManagedObjectContext*) context;

+(instancetype) objectWithKeyPath:(NSString*) attribute equalsToObject:(id) value inManagedObjectContext:(NSManagedObjectContext*) context;

+(instancetype) objectMatchingPredicate:(NSPredicate*) predicate inManagedObjectContext:(NSManagedObjectContext*) context;

+(NSPredicate*) cleanupPredicateForCutoffDate:(NSDate*) cutoffDate;
+(void) cleanupInManagedObjectContext:(NSManagedObjectContext*) objectContext cutOffDate:(NSDate*) cutoffDate;

@end


// ---

@interface NSManagedObject (GeneratedMethods)
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;

@end


@interface NSManagedObjectContext (CoreDataAdditions)

-(NSManagedObject*) managedObjectForURIRepresentation:(NSURL*) url error:(NSError**) error;
-(NSMutableArray*) existingObjectsOfClass:(Class) objClass inCollection:(id<NSFastEnumeration>) objCollection;

@end

extern NSString* const BSWillDeleteManagedObjectsNotification;
extern NSString* const BSManagedObjectIDCollectionKey;
extern NSString* const BSManagedObjectIDKey;

extern NSString* const BSManagedObjectCollectionKey;
extern NSString* const BSManagedObjectContextKey;


