#import "BSSpeechType.h"
#import "FoundationAdditions.h"
NSString* const BSSpeechTypeModifiedNotification = @"BSSpeechTypeModifiedNotification";

@interface BSSpeechType ()

// Private interface goes here.

@end


@implementation BSSpeechType {
    NSDate* _lastUpdateDate;
}


-(void)awakeFromInsert
{
    [super awakeFromInsert];
    
    static NSArray* itemOrderSortDescriptors;
    static NSPredicate* predicate;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        itemOrderSortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"itemOrder" ascending:NO]];
        predicate = [NSPredicate predicateWithFormat:@"itemOrder != nil"];
    });
    
    NSManagedObjectContext* context = self.managedObjectContext;
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.entity = [[self class] entityInManagedObjectContext:context];
    fetch.predicate = predicate;
    fetch.fetchLimit  = 1;
    fetch.sortDescriptors = itemOrderSortDescriptors;
    BSSpeechType* highestItem = [[context executeFetchRequest:fetch error:nil] firstObject];
    if (highestItem) {
        self.primitiveItemOrderValue = highestItem.itemOrderValue + 1;
    } else {
        self.primitiveItemOrder = @(1);
    }
    self.primitiveCreateDate = [NSDate date];
}


-(void)willSave
{
    [super willSave];
    if ([self isUpdated] && ![self isDeleted]) {
        // new records will always have updated date to nil.
        if (![_lastUpdateDate isEqualToDate:self.updateDate]) {
            if (!_lastUpdateDate) {
                _lastUpdateDate = [NSDate date];
            }
            self.updateDate = _lastUpdateDate;
        }
    }
}

-(void)didSave
{
    [super didSave];
    // reset last update variable for the next save cycle.
    _lastUpdateDate = nil;
}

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


+(NSArray*) listInManagedObjectContext:(NSManagedObjectContext*) objectContext
{
    if (!objectContext) {
        BSDebugLog(@"Nil object context");
        return nil;
    }
    NSFetchRequest* fetch = [NSFetchRequest new];
    fetch.sortDescriptors = [[self class] defaultSortDescriptors];
    fetch.entity = [[self class] entityInManagedObjectContext:objectContext];
    NSArray* objects = [objectContext executeFetchRequest:fetch error:nil];
    return objects;
}
@end
