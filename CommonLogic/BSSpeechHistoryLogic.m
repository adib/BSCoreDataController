//
//  BSSpeechHistoryLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSCoreDataController.h"
#import "BSSpeechLog.h"
#import "BSSpeechHistoryLogic.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechHistoryReport.h"

#import "MGTemplateEngine.h"

@interface BSSpeechHistoryLogic ()

@property (nonatomic) BOOL addNotificationsEnabled;

#if TARGET_OS_IPHONE
@property (nonatomic,strong,readonly) NSMutableArray* dailySpeechHistory;
@property (nonatomic,strong,readonly) NSMutableArray* historyLabels;
#endif

@property (nonatomic,strong,readonly) NSDateFormatter* historyLabelDateFormatter;

@end

@implementation BSSpeechHistoryLogic

- (void) notifyTimerAdded
{
    if (!self.addNotificationsEnabled) {
        return;
    }
    
	NSNotificationQueue* queue = [NSNotificationQueue defaultQueue];
	[queue
	 enqueueNotification:[NSNotification notificationWithName:BSSpeechHistoryLogicTimerAddedNotification object:self userInfo:nil]
	 postingStyle:NSPostWhenIdle
	 coalesceMask:NSNotificationCoalescingOnName|NSNotificationCoalescingOnSender
	 forModes:nil
	 ];
}

#if TARGET_OS_IPHONE
-(NSString*) formattedHistoryLabelAtIndex:(NSUInteger) historyIndex
{
    NSDate* dateTitle = [self objectInHistoryLabelsAtIndex:historyIndex];
    
    NSCalendar* cal = [NSCalendar currentCalendar];
    const unsigned unitFlags = NSYearCalendarUnit | NSMonthCalendarUnit |  NSDayCalendarUnit;
    NSDateComponents* todayComps = [cal components:unitFlags fromDate:[NSDate date]];
    NSDateComponents* titleComps = [cal components:unitFlags fromDate:dateTitle];
    
    if (todayComps.day == titleComps.day && todayComps.month == titleComps.month && todayComps.year == titleComps.year) {
        return NSLocalizedString(@"Today",@"Relative date");
    } else {
        return [self.historyLabelDateFormatter stringFromDate:dateTitle];
    }
}
#endif

#if TARGET_OS_IPHONE
-(void) reloadData
{
    NSArray* speechLog = [BSSpeechLog listInManagedObjectContext:self.managedObjectContext];
    for (BSSpeechTimerModel* model in speechLog) {
        [self addSpeechTimer:model];
    }
}

-(void) addSpeechTimer:(BSSpeechTimerModel*) model
{
	NSDate* bucketLabel = model.startTime;
	if (bucketLabel == nil) {
		return;
	}
	NSMutableArray* historyLabels = self.historyLabels;
    NSMutableArray* dailySpeechHistory  = self.dailySpeechHistory;
	//BSSpeechTimerModel* item = [[model copy] autorelease];
    BSSpeechTimerModel* item = model; // todo: should copy?
	NSCalendar* cal = [NSCalendar currentCalendar];
	const unsigned unitFlags = NSYearCalendarUnit | NSMonthCalendarUnit |  NSDayCalendarUnit;
	NSDateComponents* bucketComponents = [cal components:unitFlags fromDate:bucketLabel];
	NSUInteger count = [historyLabels count];
	NSMutableArray* bucket = nil;
	if (count > 0) {
		for (NSInteger i=count-1; i>=0; i--) {
			NSDate* cur = [historyLabels objectAtIndex:i];
			NSDate* lower = i > 0 ? [historyLabels objectAtIndex:i-1] : nil;
			NSDateComponents* comps = [cal components:unitFlags fromDate:cur];
			if (comps.day == bucketComponents.day && comps.month == bucketComponents.month && comps.year == bucketComponents.year) {
				bucket = [dailySpeechHistory objectAtIndex:i];
				break;
			} else if (lower == nil || [lower compare:cur] == NSOrderedAscending) {
				// we've overshot.
				bucket = [NSMutableArray arrayWithCapacity:7];
				[historyLabels insertObject:bucketLabel atIndex:i];
				[dailySpeechHistory insertObject:bucket atIndex:i];
				break;
			}
		}
	}
	if (bucket == nil) {
		// initial
		bucket = [NSMutableArray new];
		[historyLabels addObject:bucketLabel];
		[dailySpeechHistory addObject:bucket];
	}
	[bucket addObject:item];
	[self notifyTimerAdded];
}
#endif

-(void) deleteAllHistoryItems
{
#if TARGET_OS_IPHONE
    for (NSArray* buckets in self.dailySpeechHistory) {
        for (NSManagedObject* obj in buckets) {
            [obj.managedObjectContext deleteObject:obj];
        }
    }
    [self.dailySpeechHistory removeAllObjects];
    [self.historyLabels removeAllObjects];
#else
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    NSArray* items = [BSSpeechLog completedItemsInManagedObjectContext:objectContext];
    for (NSManagedObject* obj in items) {
        [objectContext deleteObject:obj];
    }
#endif
}


#if TARGET_OS_IPHONE
- (NSUInteger) countOfHistoryLabels
{
	return self.historyLabels.count;
}

- (NSDate*) objectInHistoryLabelsAtIndex:(NSUInteger) index
{
	return [self.historyLabels objectAtIndex:index];
}


- (NSUInteger) countOfSpeechTimersAtHistoryIndex:(NSUInteger) historyLabelIndex
{
	return [[self.dailySpeechHistory objectAtIndex:historyLabelIndex] count];
}


-(BSSpeechTimerModel*) speechTimerAtHindex:(NSUInteger) timerIndex atHistoryIndex:(NSUInteger) historyLabelIndex
{
	return [[self.dailySpeechHistory objectAtIndex:historyLabelIndex] objectAtIndex:timerIndex];
}   

#endif // TARGET_OS_IPHONE


-(void) generateReportWithCompletionHandler:(void(^)(BSSpeechHistoryReport* report,NSError* errorOrNil)) completionHandler
{
#if TARGET_OS_IPHONE
    NSMutableArray* itemsID = [NSMutableArray new];
    for (NSArray* buckets in self.dailySpeechHistory) {
        for (NSManagedObject* obj in buckets) {
            [itemsID addObject:obj.objectID];
        }
    }
#endif
    NSOperationQueue* callbackQueue = [NSOperationQueue currentQueue];

    NSManagedObjectContext* parentContext = self.managedObjectContext;
    NSManagedObjectContext* childContext = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];

    [childContext performBlock:^{
        [childContext setParentContext:parentContext];
#if TARGET_OS_IPHONE
        NSMutableArray* items = [NSMutableArray arrayWithCapacity:itemsID.count];
        for (NSManagedObjectID* objID in itemsID) {
            NSManagedObject* obj = [childContext objectWithID:objID];
            if(obj) {
                [items addObject:obj];
            }
        }
#else //  for mac
        NSArray* items = [BSSpeechLog completedItemsInManagedObjectContext:childContext];
#endif // TARGET_OS_IPHONE
        BSSpeechHistoryReport* report = [[BSSpeechHistoryReport alloc] initWithTimerModels:items];
        // TODO: allow CSV only or HTML only report generation.
        [report generate];
        [callbackQueue addOperationWithBlock:^{
            completionHandler(report,nil);
        }];
    }];
}


#pragma mark Notification Handlers

#if TARGET_OS_IPHONE

-(void) documentAvailable:(NSNotification*) notification
{
    _historyLabels = nil;
    _dailySpeechHistory = nil;
}



-(void) coreDataControllerStoresWillChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
}


-(void) coreDataControllerStoresDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
}


-(void) coreDataControllerDidMergeFromUbiquituousContentChanges:(NSNotification*) notification
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    if ([notification.object managedObjectContext] != objectContext) {
        return;
    }
    NSDictionary* userInfo = notification.userInfo;
    for (NSManagedObject* obj in userInfo[NSDeletedObjectsKey]) {
        if ([obj isKindOfClass:[BSSpeechTimerModel class]]) {
            NSManagedObjectID* objID = obj.objectID;
            BSSpeechTimerModel* timerModel = [objectContext existingObjectWithID:objID error:nil];
            if (timerModel) {
                // TODO: remove speech timer model. This is only applicable for iOS
            }
        }
    }
    
    for (NSManagedObject* obj in userInfo[NSInsertedObjectsKey]) {
        if ([obj isKindOfClass:[BSSpeechTimerModel class]]) {
            NSManagedObjectID* objID = obj.objectID;
            BSSpeechTimerModel* timerModel = [objectContext existingObjectWithID:objID error:nil];
            if (timerModel) {
                // TODO: add speech timer model. This is only applicable for iOS
            }
        }
    }
}

#endif


#pragma mark Property Access

#if TARGET_OS_IPHONE
@synthesize historyLabels = _historyLabels;

-(NSMutableArray *)historyLabels
{
    if (!_historyLabels && self.managedObjectContext) {
        _historyLabels = [NSMutableArray new];
        [self reloadData];
        self.addNotificationsEnabled = YES;
    }
    return _historyLabels;
}

@synthesize dailySpeechHistory = _dailySpeechHistory;

-(NSMutableArray *)dailySpeechHistory
{
    if (!_dailySpeechHistory) {
        _dailySpeechHistory = [NSMutableArray new];
    }
    return _dailySpeechHistory;
}


@synthesize historyLabelDateFormatter = _historyLabelDateFormatter;

-(NSDateFormatter *)historyLabelDateFormatter
{
    if (!_historyLabelDateFormatter) {
        _historyLabelDateFormatter = [NSDateFormatter new];
        _historyLabelDateFormatter.dateStyle = NSDateFormatterMediumStyle;

    }
    return _historyLabelDateFormatter;
}

#endif // TARGET_OS_IPHONE

#pragma mark State Restoration

#if TARGET_OS_IPHONE

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    // TODO
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    // TODO
}

#endif // TARGET_OS_IPHONE

#pragma mark NSObject

-(id)init
{
    if((self = [super init])) {
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
#if TARGET_OS_IPHONE
        [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDocumentAvailableNotification object:nil];
        
        [nc addObserver:self selector:@selector(coreDataControllerDidMergeFromUbiquituousContentChanges:) name:BSCoreDataControllerDidMergeFromUbiquitousContentChanges object:nil];
        [nc addObserver:self selector:@selector(coreDataControllerStoresWillChange:) name:BSCoreDataControllerStoresWillChangeNotification object:nil];
        [nc addObserver:self selector:@selector(coreDataControllerStoresDidChange:) name:BSCoreDataControllerStoresDidChangeNotification object:nil];

#endif // TARGET_OS_IPHONE

    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}
@end


//
NSString* const BSSpeechHistoryLogicTimerAddedNotification = @"BSSpeechHistoryLogicTimerAddedNotification";

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechHistoryLogic)
