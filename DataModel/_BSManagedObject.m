// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSManagedObject.m instead.

#import "_BSManagedObject.h"

const struct BSManagedObjectAttributes BSManagedObjectAttributes = {
	.extensiblePropertiesData = @"extensiblePropertiesData",
	.ticdsSyncID = @"ticdsSyncID",
};

const struct BSManagedObjectRelationships BSManagedObjectRelationships = {
};

const struct BSManagedObjectFetchedProperties BSManagedObjectFetchedProperties = {
	.fetchedProperty = @"fetchedProperty",
};

@implementation BSManagedObjectID
@end

@implementation _BSManagedObject

+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription insertNewObjectForEntityForName:@"ManagedObject" inManagedObjectContext:moc_];
}

+ (NSString*)entityName {
	return @"ManagedObject";
}

+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription entityForName:@"ManagedObject" inManagedObjectContext:moc_];
}

- (BSManagedObjectID*)objectID {
	return (BSManagedObjectID*)[super objectID];
}

+ (NSSet*)keyPathsForValuesAffectingValueForKey:(NSString*)key {
	NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
	

	return keyPaths;
}




@dynamic extensiblePropertiesData;






@dynamic ticdsSyncID;








@dynamic fetchedProperty;




@end
