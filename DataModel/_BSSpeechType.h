// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechType.h instead.

#import <CoreData/CoreData.h>
#import "BSSpeechTimerModel.h"

extern const struct BSSpeechTypeAttributes {
	__unsafe_unretained NSString *createDate;
	__unsafe_unretained NSString *itemOrder;
	__unsafe_unretained NSString *updateDate;
} BSSpeechTypeAttributes;

extern const struct BSSpeechTypeRelationships {
} BSSpeechTypeRelationships;

extern const struct BSSpeechTypeFetchedProperties {
} BSSpeechTypeFetchedProperties;






@interface BSSpeechTypeID : NSManagedObjectID {}
@end

@interface _BSSpeechType : BSSpeechTimerModel {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechTypeID*)objectID;





@property (nonatomic, strong) NSDate* createDate;



//- (BOOL)validateCreateDate:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSNumber* itemOrder;



@property float itemOrderValue;
- (float)itemOrderValue;
- (void)setItemOrderValue:(float)value_;

//- (BOOL)validateItemOrder:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSDate* updateDate;



//- (BOOL)validateUpdateDate:(id*)value_ error:(NSError**)error_;






@end

@interface _BSSpeechType (CoreDataGeneratedAccessors)

@end

@interface _BSSpeechType (CoreDataGeneratedPrimitiveAccessors)


- (NSDate*)primitiveCreateDate;
- (void)setPrimitiveCreateDate:(NSDate*)value;




- (NSNumber*)primitiveItemOrder;
- (void)setPrimitiveItemOrder:(NSNumber*)value;

- (float)primitiveItemOrderValue;
- (void)setPrimitiveItemOrderValue:(float)value_;




- (NSDate*)primitiveUpdateDate;
- (void)setPrimitiveUpdateDate:(NSDate*)value;




@end
