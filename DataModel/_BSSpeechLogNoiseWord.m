// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLogNoiseWord.m instead.

#import "_BSSpeechLogNoiseWord.h"

const struct BSSpeechLogNoiseWordAttributes BSSpeechLogNoiseWordAttributes = {
	.noiseWordText = @"noiseWordText",
	.occurrenceCount = @"occurrenceCount",
};

const struct BSSpeechLogNoiseWordRelationships BSSpeechLogNoiseWordRelationships = {
	.speechLog = @"speechLog",
};

const struct BSSpeechLogNoiseWordFetchedProperties BSSpeechLogNoiseWordFetchedProperties = {
};

@implementation BSSpeechLogNoiseWordID
@end

@implementation _BSSpeechLogNoiseWord

+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription insertNewObjectForEntityForName:@"SpeechLogNoiseWord" inManagedObjectContext:moc_];
}

+ (NSString*)entityName {
	return @"SpeechLogNoiseWord";
}

+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription entityForName:@"SpeechLogNoiseWord" inManagedObjectContext:moc_];
}

- (BSSpeechLogNoiseWordID*)objectID {
	return (BSSpeechLogNoiseWordID*)[super objectID];
}

+ (NSSet*)keyPathsForValuesAffectingValueForKey:(NSString*)key {
	NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
	
	if ([key isEqualToString:@"occurrenceCountValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"occurrenceCount"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}

	return keyPaths;
}




@dynamic noiseWordText;






@dynamic occurrenceCount;



- (int32_t)occurrenceCountValue {
	NSNumber *result = [self occurrenceCount];
	return [result intValue];
}

- (void)setOccurrenceCountValue:(int32_t)value_ {
	[self setOccurrenceCount:[NSNumber numberWithInt:value_]];
}

- (int32_t)primitiveOccurrenceCountValue {
	NSNumber *result = [self primitiveOccurrenceCount];
	return [result intValue];
}

- (void)setPrimitiveOccurrenceCountValue:(int32_t)value_ {
	[self setPrimitiveOccurrenceCount:[NSNumber numberWithInt:value_]];
}





@dynamic speechLog;

	






@end
