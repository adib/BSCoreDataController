// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLogNoiseWord.h instead.

#import <CoreData/CoreData.h>
#import "KSExtensibleManagedObject.h"

extern const struct BSSpeechLogNoiseWordAttributes {
	__unsafe_unretained NSString *noiseWordText;
	__unsafe_unretained NSString *occurrenceCount;
} BSSpeechLogNoiseWordAttributes;

extern const struct BSSpeechLogNoiseWordRelationships {
	__unsafe_unretained NSString *speechLog;
} BSSpeechLogNoiseWordRelationships;

extern const struct BSSpeechLogNoiseWordFetchedProperties {
} BSSpeechLogNoiseWordFetchedProperties;

@class BSSpeechLog;




@interface BSSpeechLogNoiseWordID : NSManagedObjectID {}
@end

@interface _BSSpeechLogNoiseWord : KSExtensibleManagedObject {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechLogNoiseWordID*)objectID;





@property (nonatomic, strong) NSString* noiseWordText;



//- (BOOL)validateNoiseWordText:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* occurrenceCount;



@property int32_t occurrenceCountValue;
- (int32_t)occurrenceCountValue;
- (void)setOccurrenceCountValue:(int32_t)value_;

//- (BOOL)validateOccurrenceCount:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) BSSpeechLog *speechLog;

//- (BOOL)validateSpeechLog:(id*)value_ error:(NSError**)error_;





@end

@interface _BSSpeechLogNoiseWord (CoreDataGeneratedAccessors)

@end

@interface _BSSpeechLogNoiseWord (CoreDataGeneratedPrimitiveAccessors)


- (NSString*)primitiveNoiseWordText;
- (void)setPrimitiveNoiseWordText:(NSString*)value;




- (NSNumber*)primitiveOccurrenceCount;
- (void)setPrimitiveOccurrenceCount:(NSNumber*)value;

- (int32_t)primitiveOccurrenceCountValue;
- (void)setPrimitiveOccurrenceCountValue:(int32_t)value_;





- (BSSpeechLog*)primitiveSpeechLog;
- (void)setPrimitiveSpeechLog:(BSSpeechLog*)value;


@end
