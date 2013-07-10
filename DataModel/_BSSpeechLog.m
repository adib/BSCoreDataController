// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLog.m instead.

#import "_BSSpeechLog.h"

const struct BSSpeechLogAttributes BSSpeechLogAttributes = {
	.completed = @"completed",
	.endLocation = @"endLocation",
	.oratorContactReference = @"oratorContactReference",
	.oratorMail = @"oratorMail",
	.oratorName = @"oratorName",
	.recordedTime = @"recordedTime",
	.startLocation = @"startLocation",
};

const struct BSSpeechLogRelationships BSSpeechLogRelationships = {
	.memos = @"memos",
	.noiseWords = @"noiseWords",
};

const struct BSSpeechLogFetchedProperties BSSpeechLogFetchedProperties = {
};

@implementation BSSpeechLogID
@end

@implementation _BSSpeechLog

+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription insertNewObjectForEntityForName:@"SpeechLog" inManagedObjectContext:moc_];
}

+ (NSString*)entityName {
	return @"SpeechLog";
}

+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription entityForName:@"SpeechLog" inManagedObjectContext:moc_];
}

- (BSSpeechLogID*)objectID {
	return (BSSpeechLogID*)[super objectID];
}

+ (NSSet*)keyPathsForValuesAffectingValueForKey:(NSString*)key {
	NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
	
	if ([key isEqualToString:@"completedValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"completed"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}
	if ([key isEqualToString:@"recordedTimeValue"]) {
		NSSet *affectingKey = [NSSet setWithObject:@"recordedTime"];
		keyPaths = [keyPaths setByAddingObjectsFromSet:affectingKey];
		return keyPaths;
	}

	return keyPaths;
}




@dynamic completed;



- (BOOL)completedValue {
	NSNumber *result = [self completed];
	return [result boolValue];
}

- (void)setCompletedValue:(BOOL)value_ {
	[self setCompleted:[NSNumber numberWithBool:value_]];
}

- (BOOL)primitiveCompletedValue {
	NSNumber *result = [self primitiveCompleted];
	return [result boolValue];
}

- (void)setPrimitiveCompletedValue:(BOOL)value_ {
	[self setPrimitiveCompleted:[NSNumber numberWithBool:value_]];
}





@dynamic endLocation;






@dynamic oratorContactReference;






@dynamic oratorMail;






@dynamic oratorName;






@dynamic recordedTime;



- (double)recordedTimeValue {
	NSNumber *result = [self recordedTime];
	return [result doubleValue];
}

- (void)setRecordedTimeValue:(double)value_ {
	[self setRecordedTime:[NSNumber numberWithDouble:value_]];
}

- (double)primitiveRecordedTimeValue {
	NSNumber *result = [self primitiveRecordedTime];
	return [result doubleValue];
}

- (void)setPrimitiveRecordedTimeValue:(double)value_ {
	[self setPrimitiveRecordedTime:[NSNumber numberWithDouble:value_]];
}





@dynamic startLocation;






@dynamic memos;

	
- (NSMutableSet*)memosSet {
	[self willAccessValueForKey:@"memos"];
  
	NSMutableSet *result = (NSMutableSet*)[self mutableSetValueForKey:@"memos"];
  
	[self didAccessValueForKey:@"memos"];
	return result;
}
	

@dynamic noiseWords;

	
- (NSMutableSet*)noiseWordsSet {
	[self willAccessValueForKey:@"noiseWords"];
  
	NSMutableSet *result = (NSMutableSet*)[self mutableSetValueForKey:@"noiseWords"];
  
	[self didAccessValueForKey:@"noiseWords"];
	return result;
}
	






@end
