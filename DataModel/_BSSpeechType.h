// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechType.h instead.

#import <CoreData/CoreData.h>
#import "BSManagedObject.h"

extern const struct BSSpeechTypeAttributes {
	__unsafe_unretained NSString *speechTypeName;
	__unsafe_unretained NSString *timeMarkBlink;
	__unsafe_unretained NSString *timeMarkGreen;
	__unsafe_unretained NSString *timeMarkRed;
	__unsafe_unretained NSString *timeMarkStop;
	__unsafe_unretained NSString *timeMarkYellow;
} BSSpeechTypeAttributes;

extern const struct BSSpeechTypeRelationships {
} BSSpeechTypeRelationships;

extern const struct BSSpeechTypeFetchedProperties {
} BSSpeechTypeFetchedProperties;









@interface BSSpeechTypeID : NSManagedObjectID {}
@end

@interface _BSSpeechType : BSManagedObject {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechTypeID*)objectID;





@property (nonatomic, strong) NSString* speechTypeName;



//- (BOOL)validateSpeechTypeName:(id*)value_ error:(NSError**)error_;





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

@interface _BSSpeechType (CoreDataGeneratedAccessors)

@end

@interface _BSSpeechType (CoreDataGeneratedPrimitiveAccessors)


- (NSString*)primitiveSpeechTypeName;
- (void)setPrimitiveSpeechTypeName:(NSString*)value;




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
