// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to BSSpeechLogMemo.h instead.

#import <CoreData/CoreData.h>
#import "BSManagedObject.h"

extern const struct BSSpeechLogMemoAttributes {
	__unsafe_unretained NSString *endDate;
	__unsafe_unretained NSString *memoText;
	__unsafe_unretained NSString *startDate;
} BSSpeechLogMemoAttributes;

extern const struct BSSpeechLogMemoRelationships {
	__unsafe_unretained NSString *speechLog;
} BSSpeechLogMemoRelationships;

extern const struct BSSpeechLogMemoFetchedProperties {
} BSSpeechLogMemoFetchedProperties;

@class BSSpeechLog;





@interface BSSpeechLogMemoID : NSManagedObjectID {}
@end

@interface _BSSpeechLogMemo : BSManagedObject {}
+ (id)insertInManagedObjectContext:(NSManagedObjectContext*)moc_;
+ (NSString*)entityName;
+ (NSEntityDescription*)entityInManagedObjectContext:(NSManagedObjectContext*)moc_;
- (BSSpeechLogMemoID*)objectID;





@property (nonatomic, strong) NSDate* endDate;



//- (BOOL)validateEndDate:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSString* memoText;



//- (BOOL)validateMemoText:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) NSDate* startDate;



//- (BOOL)validateStartDate:(id*)value_ error:(NSError**)error_;





@property (nonatomic, strong) BSSpeechLog *speechLog;

//- (BOOL)validateSpeechLog:(id*)value_ error:(NSError**)error_;





@end

@interface _BSSpeechLogMemo (CoreDataGeneratedAccessors)

@end

@interface _BSSpeechLogMemo (CoreDataGeneratedPrimitiveAccessors)


- (NSDate*)primitiveEndDate;
- (void)setPrimitiveEndDate:(NSDate*)value;




- (NSString*)primitiveMemoText;
- (void)setPrimitiveMemoText:(NSString*)value;




- (NSDate*)primitiveStartDate;
- (void)setPrimitiveStartDate:(NSDate*)value;





- (BSSpeechLog*)primitiveSpeechLog;
- (void)setPrimitiveSpeechLog:(BSSpeechLog*)value;


@end
