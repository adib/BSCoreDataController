#import "_BSSpeechType.h"
#import "BSSpeechTimerModel.h"
#import "BSSpeechTypeEntity.h"
// ---

@interface BSSpeechType : _BSSpeechType<BSSpeechTypeEntity> {}
// Custom logic goes here.
+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext;
+(NSArray*) defaultSortDescriptors;


@end

extern NSString* const BSSpeechTypeModifiedNotification;
