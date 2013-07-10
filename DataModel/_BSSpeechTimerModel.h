// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechTimerModel.h instead.

#import <CoreData/CoreData.h>
#import "BSManagedObject.h"

extern const struct BSSpeechTimerModelAttributes {
	__unsafe_unretained NSString *accumulator;
	__unsafe_unretained NSString *speechTypeName;
	__unsafe_unretained NSString *startTime;
	__unsafe_unretained NSString *stopTime;
	__unsafe_unretained NSString *timeMarkBlink;
	__unsafe_unretained NSString *timeMarkGreen;
	__unsafe_unretained NSString *timeMarkRed;
	__unsafe_unretained NSString *timeMarkStop;
	__unsafe_unretained NSString *timeMarkYellow;
} BSSpeechTimerModelAttributes;

extern const struct BSSpeechTimerModelRelationships {
} BSSpeechTimerModelRelationships;

extern const struct BSSpeechTimerModelFetchedProperties {
} BSSpeechTimerModelFetchedProperties;












@interface BSSpeechTimerModelID : NSManagedObjectID {}
@end

@interface _BSSpeechTimerModel : BSManagedObject {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechTimerModelID*)objectID;





@property (nonatomic, strong) NSNumber* accumulator;



@property double accumulatorValue;
- (double)accumulatorValue;
- (void)setAccumulatorValue:(double)value_;

//- (BOOL)validateAccumulator:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* speechTypeName;



//- (BOOL)validateSpeechTypeName:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSDate* startTime;



//- (BOOL)validateStartTime:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSDate* stopTime;



//- (BOOL)validateStopTime:(id*)value_ error:(NSError**)error_;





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






@end

@interface _BSSpeechTimerModel (CoreDataGeneratedAccessors)

@end

@interface _BSSpeechTimerModel (CoreDataGeneratedPrimitiveAccessors)


- (NSNumber*)primitiveAccumulator;
- (void)setPrimitiveAccumulator:(NSNumber*)value;

- (double)primitiveAccumulatorValue;
- (void)setPrimitiveAccumulatorValue:(double)value_;




- (NSString*)primitiveSpeechTypeName;
- (void)setPrimitiveSpeechTypeName:(NSString*)value;




- (NSDate*)primitiveStartTime;
- (void)setPrimitiveStartTime:(NSDate*)value;




- (NSDate*)primitiveStopTime;
- (void)setPrimitiveStopTime:(NSDate*)value;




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




@end
