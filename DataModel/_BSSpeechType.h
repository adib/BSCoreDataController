// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechType.h instead.

#import <CoreData/CoreData.h>
#import "BSSpeechTimerModel.h"

extern const struct BSSpeechTypeAttributes {
	__unsafe_unretained NSString *itemOrder;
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





@property (nonatomic, strong) NSNumber* itemOrder;



@property float itemOrderValue;
- (float)itemOrderValue;
- (void)setItemOrderValue:(float)value_;

//- (BOOL)validateItemOrder:(id*)value_ error:(NSError**)error_;






@end

@interface _BSSpeechType (CoreDataGeneratedAccessors)

@end

@interface _BSSpeechType (CoreDataGeneratedPrimitiveAccessors)


- (NSNumber*)primitiveItemOrder;
- (void)setPrimitiveItemOrder:(NSNumber*)value;

- (float)primitiveItemOrderValue;
- (void)setPrimitiveItemOrderValue:(float)value_;




@end
