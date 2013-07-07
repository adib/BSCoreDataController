// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSManagedObject.h instead.

#import <CoreData/CoreData.h>
#import "KSExtensibleManagedObject.h"

extern const struct BSManagedObjectAttributes {
	__unsafe_unretained NSString *extensiblePropertiesData;
	__unsafe_unretained NSString *ticdsSyncID;
} BSManagedObjectAttributes;

extern const struct BSManagedObjectRelationships {
} BSManagedObjectRelationships;

extern const struct BSManagedObjectFetchedProperties {
	__unsafe_unretained NSString *fetchedProperty;
} BSManagedObjectFetchedProperties;





@interface BSManagedObjectID : NSManagedObjectID {}
@end

@interface _BSManagedObject : KSExtensibleManagedObject {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSManagedObjectID*)objectID;





@property (nonatomic, strong) NSData* extensiblePropertiesData;



//- (BOOL)validateExtensiblePropertiesData:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* ticdsSyncID;



//- (BOOL)validateTicdsSyncID:(id*)value_ error:(NSError**)error_;





@property (nonatomic, readonly) NSArray *fetchedProperty;


@end

@interface _BSManagedObject (CoreDataGeneratedAccessors)

@end

@interface _BSManagedObject (CoreDataGeneratedPrimitiveAccessors)


- (NSData*)primitiveExtensiblePropertiesData;
- (void)setPrimitiveExtensiblePropertiesData:(NSData*)value;




- (NSString*)primitiveTicdsSyncID;
- (void)setPrimitiveTicdsSyncID:(NSString*)value;




@end
