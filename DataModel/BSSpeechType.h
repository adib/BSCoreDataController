#import "_BSSpeechType.h"
#import "BSSpeechTimerModel.h"

// ---

@interface BSSpeechType : _BSSpeechType {}
// Custom logic goes here.
+(NSMutableArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext;
+(NSArray*) defaultSortDescriptors;
@end
