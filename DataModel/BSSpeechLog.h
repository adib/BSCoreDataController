#import "_BSSpeechLog.h"

#import "BSSpeechLogEntry.h"

@interface BSSpeechLog : _BSSpeechLog <BSSpeechLogEntry> {}
// Custom logic goes here.
+(NSArray*) defaultSortDescriptors;
+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext;

#if !TARGET_OS_IPHONE
// these are used only on the Mac
@property (nonatomic,readonly) BOOL isTimeMarkGreen;
@property (nonatomic,readonly) BOOL isTimeMarkYellow;
@property (nonatomic,readonly) BOOL isTimeMarkRed;
@property (nonatomic,readonly) BOOL isTimeMarkBlink;
@property (nonatomic,readonly) BOOL isTimeMarkStop;
+(NSArray*) completedItemsInManagedObjectContext:(NSManagedObjectContext*) objectContext;
+(BOOL) hasCompletedItemsInManagedObjectContext:(NSManagedObjectContext*) objectContext;

#endif
@end

extern NSString* const BSSpeechLogKey;
