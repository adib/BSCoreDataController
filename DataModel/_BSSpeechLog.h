// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLog.h instead.

#import <CoreData/CoreData.h>
#import "BSManagedObject.h"

extern const struct BSSpeechLogAttributes {
	__unsafe_unretained NSString *completed;
	__unsafe_unretained NSString *endDate;
	__unsafe_unretained NSString *endLocation;
	__unsafe_unretained NSString *oratorContactReference;
	__unsafe_unretained NSString *oratorMail;
	__unsafe_unretained NSString *oratorName;
	__unsafe_unretained NSString *recordedTime;
	__unsafe_unretained NSString *speechTypeName;
	__unsafe_unretained NSString *startDate;
	__unsafe_unretained NSString *startLocation;
	__unsafe_unretained NSString *timeMarkBlink;
	__unsafe_unretained NSString *timeMarkGreen;
	__unsafe_unretained NSString *timeMarkRed;
	__unsafe_unretained NSString *timeMarkStop;
	__unsafe_unretained NSString *timeMarkYellow;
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






@interface BSSpeechLogID : NSManagedObjectID {}
@end

@interface _BSSpeechLog : BSManagedObject {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechLogID*)objectID;





@property (nonatomic, strong) NSNumber* completed;



@property BOOL completedValue;
- (BOOL)completedValue;
- (void)setCompletedValue:(BOOL)value_;

//- (BOOL)validateCompleted:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSData* endDate;



//- (BOOL)validateEndDate:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id endLocation;



//- (BOOL)validateEndLocation:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id oratorContactReference;



//- (BOOL)validateOratorContactReference:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* oratorMail;



//- (BOOL)validateOratorMail:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* oratorName;



//- (BOOL)validateOratorName:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* recordedTime;



@property double recordedTimeValue;
- (double)recordedTimeValue;
- (void)setRecordedTimeValue:(double)value_;

//- (BOOL)validateRecordedTime:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* speechTypeName;



//- (BOOL)validateSpeechTypeName:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSData* startDate;



//- (BOOL)validateStartDate:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) id startLocation;



//- (BOOL)validateStartLocation:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* timeMarkBlink;



@property double timeMarkBlinkValue;
- (double)timeMarkBlinkValue;
- (void)setTimeMarkBlinkValue:(double)value_;

//- (BOOL)validateTimeMarkBlink:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* timeMarkGreen;



@property double timeMarkGreenValue;
- (double)timeMarkGreenValue;
- (void)setTimeMarkGreenValue:(double)value_;

//- (BOOL)validateTimeMarkGreen:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* timeMarkRed;



@property double timeMarkRedValue;
- (double)timeMarkRedValue;
- (void)setTimeMarkRedValue:(double)value_;

//- (BOOL)validateTimeMarkRed:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* timeMarkStop;



@property double timeMarkStopValue;
- (double)timeMarkStopValue;
- (void)setTimeMarkStopValue:(double)value_;

//- (BOOL)validateTimeMarkStop:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* timeMarkYellow;



@property double timeMarkYellowValue;
- (double)timeMarkYellowValue;
- (void)setTimeMarkYellowValue:(double)value_;

//- (BOOL)validateTimeMarkYellow:(id*)value_ error:(NSError**)error_;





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




- (NSData*)primitiveEndDate;
- (void)setPrimitiveEndDate:(NSData*)value;




- (id)primitiveEndLocation;
- (void)setPrimitiveEndLocation:(id)value;




- (id)primitiveOratorContactReference;
- (void)setPrimitiveOratorContactReference:(id)value;




- (NSString*)primitiveOratorMail;
- (void)setPrimitiveOratorMail:(NSString*)value;




- (NSString*)primitiveOratorName;
- (void)setPrimitiveOratorName:(NSString*)value;




- (NSNumber*)primitiveRecordedTime;
- (void)setPrimitiveRecordedTime:(NSNumber*)value;

- (double)primitiveRecordedTimeValue;
- (void)setPrimitiveRecordedTimeValue:(double)value_;




- (NSString*)primitiveSpeechTypeName;
- (void)setPrimitiveSpeechTypeName:(NSString*)value;




- (NSData*)primitiveStartDate;
- (void)setPrimitiveStartDate:(NSData*)value;




- (id)primitiveStartLocation;
- (void)setPrimitiveStartLocation:(id)value;




- (NSNumber*)primitiveTimeMarkBlink;
- (void)setPrimitiveTimeMarkBlink:(NSNumber*)value;

- (double)primitiveTimeMarkBlinkValue;
- (void)setPrimitiveTimeMarkBlinkValue:(double)value_;




- (NSNumber*)primitiveTimeMarkGreen;
- (void)setPrimitiveTimeMarkGreen:(NSNumber*)value;

- (double)primitiveTimeMarkGreenValue;
- (void)setPrimitiveTimeMarkGreenValue:(double)value_;




- (NSNumber*)primitiveTimeMarkRed;
- (void)setPrimitiveTimeMarkRed:(NSNumber*)value;

- (double)primitiveTimeMarkRedValue;
- (void)setPrimitiveTimeMarkRedValue:(double)value_;




- (NSNumber*)primitiveTimeMarkStop;
- (void)setPrimitiveTimeMarkStop:(NSNumber*)value;

- (double)primitiveTimeMarkStopValue;
- (void)setPrimitiveTimeMarkStopValue:(double)value_;




- (NSNumber*)primitiveTimeMarkYellow;
- (void)setPrimitiveTimeMarkYellow:(NSNumber*)value;

- (double)primitiveTimeMarkYellowValue;
- (void)setPrimitiveTimeMarkYellowValue:(double)value_;





- (NSMutableSet*)primitiveMemos;
- (void)setPrimitiveMemos:(NSMutableSet*)value;



- (NSMutableSet*)primitiveNoiseWords;
- (void)setPrimitiveNoiseWords:(NSMutableSet*)value;


@end
