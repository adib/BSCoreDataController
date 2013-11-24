// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechType.m instead.

#import "_BSSpeechType.h"

const struct BSSpeechTypeAttributes BSSpeechTypeAttributes = {
	.createDate = @"createDate",
	.itemOrder = @"itemOrder",
	.updateDate = @"updateDate",
};

const struct BSSpeechTypeRelationships BSSpeechTypeRelationships = {
};

const struct BSSpeechTypeFetchedProperties BSSpeechTypeFetchedProperties = {
};

@implementation BSSpeechTypeID
@end

@implementation _BSSpeechType

+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription insertNewObjectForEntityForName:@"SpeechType" inManagedObjectContext:moc_];
}

+ (NSString*)entityName {
	return @"SpeechType";
}

+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription entityForName:@"SpeechType" inManagedObjectContext:moc_];
}

- (BSSpeechTypeID*)objectID {
	return (BSSpeechTypeID*)[super objectID];
}

+ (NSSet*)keyPathsForValuesAffectingValueForKey:(NSString*)key {
	NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
	
	if ([key isEqualToString:@"itemOrderValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"itemOrder"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}

	return keyPaths;
}




@dynamic createDate;






@dynamic itemOrder;



- (float)itemOrderValue {
	NSNumber *result = [self itemOrder];
	return [result floatValue];
}

- (void)setItemOrderValue:(float)value_ {
	[self setItemOrder:[NSNumber numberWithFloat:value_]];
}

- (float)primitiveItemOrderValue {
	NSNumber *result = [self primitiveItemOrder];
	return [result floatValue];
}

- (void)setPrimitiveItemOrderValue:(float)value_ {
	[self setPrimitiveItemOrder:[NSNumber numberWithFloat:value_]];
}





@dynamic updateDate;











@end
