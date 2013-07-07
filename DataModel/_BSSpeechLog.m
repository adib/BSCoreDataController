// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLog.m instead.

#import "_BSSpeechLog.h"

const struct BSSpeechLogAttributes BSSpeechLogAttributes = {
	.completed = @"completed",
	.endDate = @"endDate",
	.endLocation = @"endLocation",
	.oratorContactReference = @"oratorContactReference",
	.oratorMail = @"oratorMail",
	.oratorName = @"oratorName",
	.recordedTime = @"recordedTime",
	.speechTypeName = @"speechTypeName",
	.startDate = @"startDate",
	.startLocation = @"startLocation",
	.timeMarkBlink = @"timeMarkBlink",
	.timeMarkGreen = @"timeMarkGreen",
	.timeMarkRed = @"timeMarkRed",
	.timeMarkStop = @"timeMarkStop",
	.timeMarkYellow = @"timeMarkYellow",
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





@dynamic endDate;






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





@dynamic speechTypeName;






@dynamic startDate;






@dynamic startLocation;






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
