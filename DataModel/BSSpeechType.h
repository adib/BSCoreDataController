#import "_BSSpeechType.h"
#import "BSSpeechTimerModel.h"

// ---

@interface BSSpeechType : _BSSpeechType {}
// Custom logic goes here.
+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext;
+(NSArray*) defaultSortDescriptors;
@end

extern NSString* const BSSpeechTypeModifiedNotification;