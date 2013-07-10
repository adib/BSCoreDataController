#import "BSSpeechType.h"


@interface BSSpeechType ()

// Private interface goes here.

@end


@implementation BSSpeechType

// Custom logic goes here.

+(NSArray*) defaultSortDescriptors
{
    static NSArray* sd;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sd = @[[NSSortDescriptor sortDescriptorWithKey:BSSpeechTypeAttributes.itemOrder ascending:YES]];
    });
    return sd;
}


+(NSMutableArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.sortDescriptors = [[self class] defaultSortDescriptors];
    fetch.entity = [[self class] entityInManagedObjectContext:objectContext];
    NSArray* objects = [objectContext executeFetchRequest:fetch error:nil];
    if (objects) {
        NSMutableArray* result = [NSMutableArray arrayWithCapacity:objects.count];
        // renumber
        [objects enumerateObjectsUsingBlock:^(BSSpeechType* obj, NSUInteger idx, BOOL *stop) {
            obj.itemOrder = @(idx);
            [result addObject:obj];
        }];
        return result;
    }
    return nil;
}
@end
