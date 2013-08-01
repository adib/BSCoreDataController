#import "BSSpeechLog.h"


@interface BSSpeechLog ()

// Private interface goes here.

@end


@implementation BSSpeechLog

// Custom logic goes here.


+(NSArray*) defaultSortDescriptors
{
    static NSArray* sd;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sd = @[[NSSortDescriptor sortDescriptorWithKey:BSSpeechTimerModelAttributes.startTime ascending:YES]];
    });
    return sd;
}


+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.sortDescriptors = [[self class] defaultSortDescriptors];
    fetch.entity = [[self class] entityInManagedObjectContext:objectContext];
    fetch.predicate = [NSPredicate predicateWithFormat:@"%@ == %@",BSSpeechLogAttributes.completed,@YES];
    NSArray* objects = [objectContext executeFetchRequest:fetch error:nil];
    return objects;
}



@end
