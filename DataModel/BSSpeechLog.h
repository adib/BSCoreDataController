#import "_BSSpeechLog.h"

@interface BSSpeechLog : _BSSpeechLog {}
// Custom logic goes here.
+(NSArray*) defaultSortDescriptors;
+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext;

@end
