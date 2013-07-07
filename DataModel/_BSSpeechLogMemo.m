// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLogMemo.m instead.

#import "_BSSpeechLogMemo.h"

const struct BSSpeechLogMemoAttributes BSSpeechLogMemoAttributes = {
	.endDate = @"endDate",
	.memoText = @"memoText",
	.startDate = @"startDate",
};

const struct BSSpeechLogMemoRelationships BSSpeechLogMemoRelationships = {
	.speechLog = @"speechLog",
};

const struct BSSpeechLogMemoFetchedProperties BSSpeechLogMemoFetchedProperties = {
};

@implementation BSSpeechLogMemoID
@end

@implementation _BSSpeechLogMemo

+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription insertNewObjectForEntityForName:@"SpeechLogMemo" inManagedObjectContext:moc_];
}

+ (NSString*)entityName {
	return @"SpeechLogMemo";
}

+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_ {
	NSParameterAssert(moc_);
	return [NSEntityDescription entityForName:@"SpeechLogMemo" inManagedObjectContext:moc_];
}

- (BSSpeechLogMemoID*)objectID {
	return (BSSpeechLogMemoID*)[super objectID];
}

+ (NSSet*)keyPathsForValuesAffectingValueForKey:(NSString*)key {
	NSSet *keyPaths = [super keyPathsForValuesAffectingValueForKey:key];
	

	return keyPaths;
}




@dynamic endDate;






@dynamic memoText;






@dynamic startDate;






@dynamic speechLog;

	






@end
