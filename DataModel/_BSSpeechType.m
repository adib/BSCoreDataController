// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechType.m instead.

#import "_BSSpeechType.h"

const struct BSSpeechTypeAttributes BSSpeechTypeAttributes = {
	.speechTypeName = @"speechTypeName",
	.timeMarkBlink = @"timeMarkBlink",
	.timeMarkGreen = @"timeMarkGreen",
	.timeMarkRed = @"timeMarkRed",
	.timeMarkStop = @"timeMarkStop",
	.timeMarkYellow = @"timeMarkYellow",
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
	
	if ([key isEqualToString:@"timeMarkBlinkValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"timeMarkBlink"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}
	if ([key isEqualToString:@"timeMarkGreenValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"timeMarkGreen"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}
	if ([key isEqualToString:@"timeMarkRedValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"timeMarkRed"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}
	if ([key isEqualToString:@"timeMarkStopValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"timeMarkStop"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}
	if ([key isEqualToString:@"timeMarkYellowValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"timeMarkYellow"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}

	return keyPaths;
}




@dynamic speechTypeName;






@dynamic timeMarkBlink;



- (double)timeMarkBlinkValue {
	NSNumber *result = [self timeMarkBlink];
	return [result doubleValue];
}

- (void)setTimeMarkBlinkValue:(double)value_ {
	[self setTimeMarkBlink:[NSNumber numberWithDouble:value_]];
}

- (double)primitiveTimeMarkBlinkValue {
	NSNumber *result = [self primitiveTimeMarkBlink];
	return [result doubleValue];
}

- (void)setPrimitiveTimeMarkBlinkValue:(double)value_ {
	[self setPrimitiveTimeMarkBlink:[NSNumber numberWithDouble:value_]];
}





@dynamic timeMarkGreen;



- (double)timeMarkGreenValue {
	NSNumber *result = [self timeMarkGreen];
	return [result doubleValue];
}

- (void)setTimeMarkGreenValue:(double)value_ {
	[self setTimeMarkGreen:[NSNumber numberWithDouble:value_]];
}

- (double)primitiveTimeMarkGreenValue {
	NSNumber *result = [self primitiveTimeMarkGreen];
	return [result doubleValue];
}

- (void)setPrimitiveTimeMarkGreenValue:(double)value_ {
	[self setPrimitiveTimeMarkGreen:[NSNumber numberWithDouble:value_]];
}





@dynamic timeMarkRed;



- (double)timeMarkRedValue {
	NSNumber *result = [self timeMarkRed];
	return [result doubleValue];
}

- (void)setTimeMarkRedValue:(double)value_ {
	[self setTimeMarkRed:[NSNumber numberWithDouble:value_]];
}

- (double)primitiveTimeMarkRedValue {
	NSNumber *result = [self primitiveTimeMarkRed];
	return [result doubleValue];
}

- (void)setPrimitiveTimeMarkRedValue:(double)value_ {
	[self setPrimitiveTimeMarkRed:[NSNumber numberWithDouble:value_]];
}





@dynamic timeMarkStop;



- (double)timeMarkStopValue {
	NSNumber *result = [self timeMarkStop];
	return [result doubleValue];
}

- (void)setTimeMarkStopValue:(double)value_ {
	[self setTimeMarkStop:[NSNumber numberWithDouble:value_]];
}

- (double)primitiveTimeMarkStopValue {
	NSNumber *result = [self primitiveTimeMarkStop];
	return [result doubleValue];
}

- (void)setPrimitiveTimeMarkStopValue:(double)value_ {
	[self setPrimitiveTimeMarkStop:[NSNumber numberWithDouble:value_]];
}





@dynamic timeMarkYellow;



- (double)timeMarkYellowValue {
	NSNumber *result = [self timeMarkYellow];
	return [result doubleValue];
}

- (void)setTimeMarkYellowValue:(double)value_ {
	[self setTimeMarkYellow:[NSNumber numberWithDouble:value_]];
}

- (double)primitiveTimeMarkYellowValue {
	NSNumber *result = [self primitiveTimeMarkYellow];
	return [result doubleValue];
}

- (void)setPrimitiveTimeMarkYellowValue:(double)value_ {
	[self setPrimitiveTimeMarkYellow:[NSNumber numberWithDouble:value_]];
}










@end
