// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLog.h instead.

#import <CoreData/CoreData.h>
#import "BSSpeechTimerModel.h"

extern const struct BSSpeechLogAttributes {
	__unsafe_unretained NSString *completed;
	__unsafe_unretained NSString *endLocation;
	__unsafe_unretained NSString *oratorContactReference;
	__unsafe_unretained NSString *oratorEmailAddresses;
	__unsafe_unretained NSString *oratorName;
	__unsafe_unretained NSString *startLocation;
} BSSpeechLogAttributes;

extern const struct BSSpeechLogRelationships {
	__unsafe_unretained NSString *memos;
	__unsafe_unretained NSString *noiseWords;
} BSSpeechLogRelationships;

extern const struct BSSpeechLogFetchedProperties {
} BSSpeechLogFetchedProperties;

@class BSSpeechLogMemo;
@class BSSpeechLogNoiseWord;


@class NSObject;
@class NSObject;
@class NSObject;

@class NSObject;

@interface BSSpeechLogID : NSManagedObjectID {}
@end

@interface _BSSpeechLog : BSSpeechTimerModel {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechLogID*)objectID;





@property (nonatomic, strong) NSNumber* completed;



@property BOOL completedValue;
- (BOOL)completedValue;
- (void)setCompletedValue:(BOOL)value_;

//- (BOOL)validateCompleted:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id endLocation;



//- (BOOL)validateEndLocation:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id oratorContactReference;



//- (BOOL)validateOratorContactReference:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id oratorEmailAddresses;



//- (BOOL)validateOratorEmailAddresses:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* oratorName;



//- (BOOL)validateOratorName:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id startLocation;



//- (BOOL)validateStartLocation:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSSet *memos;

- (NSMutableSet*)memosSet;




@property (nonatomic, strong) NSSet *noiseWords;

- (NSMutableSet*)noiseWordsSet;





@end

@interface _BSSpeechLog (CoreDataGeneratedAccessors)

- (void)addMemos:(NSSet*)value_;
- (void)removeMemos:(NSSet*)value_;
- (void)addMemosObject:(BSSpeechLogMemo*)value_;
- (void)removeMemosObject:(BSSpeechLogMemo*)value_;

- (void)addNoiseWords:(NSSet*)value_;
- (void)removeNoiseWords:(NSSet*)value_;
- (void)addNoiseWordsObject:(BSSpeechLogNoiseWord*)value_;
- (void)removeNoiseWordsObject:(BSSpeechLogNoiseWord*)value_;

@end

@interface _BSSpeechLog (CoreDataGeneratedPrimitiveAccessors)


- (NSNumber*)primitiveCompleted;
- (void)setPrimitiveCompleted:(NSNumber*)value;

- (BOOL)primitiveCompletedValue;
- (void)setPrimitiveCompletedValue:(BOOL)value_;




- (id)primitiveEndLocation;
- (void)setPrimitiveEndLocation:(id)value;




- (id)primitiveOratorContactReference;
- (void)setPrimitiveOratorContactReference:(id)value;




- (id)primitiveOratorEmailAddresses;
- (void)setPrimitiveOratorEmailAddresses:(id)value;




- (NSString*)primitiveOratorName;
- (void)setPrimitiveOratorName:(NSString*)value;




- (id)primitiveStartLocation;
- (void)setPrimitiveStartLocation:(id)value;





- (NSMutableSet*)primitiveMemos;
- (void)setPrimitiveMemos:(NSMutableSet*)value;



- (NSMutableSet*)primitiveNoiseWords;
- (void)setPrimitiveNoiseWords:(NSMutableSet*)value;


@end
