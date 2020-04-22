//
//  BSSpeechHistoryLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//
#if TARGET_OS_IPHONE
#import "Flurry.h"
#endif
#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"
#import "BSCoreDataController.h"
#import "BSSpeechLog.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechHistoryLogic.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechHistoryReport.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechType.h"
#import "MGTemplateEngine.h"

#import "BSSpeechHistoryLogic_Protected.h"

@implementation BSSpeechHistoryLogic {
    BOOL _loaded;
}

-(void) commonInit
{
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    
    [nc addObserver:self selector:@selector(coreDataControllerDidMergeFromUbiquituousContentChanges:) name:BSCoreDataControllerDidMergeFromUbiquitousContentChanges object:nil];
    [nc addObserver:self selector:@selector(coreDataControllerStoresWillChange:) name:BSCoreDataControllerStoresWillChangeNotification object:nil];
    [nc addObserver:self selector:@selector(coreDataControllerStoresDidChange:) name:BSCoreDataControllerStoresDidChangeNotification object:nil];
    [nc addObserver:self selector:@selector(speechLogAdded:) name:BSSpeechTimerLogicSpeechLogAddedNotification object:nil];
}

-(BOOL) loadData
{
    if (_loaded) {
        return _loaded;
    }
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    if (!objectContext) {
        return _loaded;
    }
    NSArray* speechLog = [BSSpeechLog listInManagedObjectContext:objectContext];
#if BETA_VERSION
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    if ([defaults boolForKey:BSSpeechTimerPrefKeyScreenshotMode]) {
        [speechLog enumerateObjectsUsingBlock:^(BSSpeechLog* log, NSUInteger idx, BOOL *stop) {
            [objectContext deleteObject:log];
        }];
        NSMutableArray* speechLogPreloaded = [NSMutableArray new];
        NSBundle* mainBundle = [NSBundle mainBundle];
        NSURL* setupFile = [mainBundle URLForResource:@"ScreenshotDataPreload" withExtension:@"plist"];
        NSDictionary* preloadDict = [NSDictionary dictionaryWithContentsOfURL:setupFile];
        NSArray* preloadList = [preloadDict objectForKey:@"preload"];
        
        NSTimeInterval __block startTime = [NSDate timeIntervalSinceReferenceDate];
        [preloadList enumerateObjectsUsingBlock:^(NSDictionary* dict, NSUInteger idx, BOOL *stop) {
            if([@"BSSpeechLog" isEqual:dict[@"className"]]) {
                NSArray* items = dict[@"items"];
                [items enumerateObjectsUsingBlock:^(NSDictionary* entry, NSUInteger idx, BOOL *stop) {
                    NSString* speechTypeName = entry[@"speechTypeName"];
                    BSSpeechLog* log = [BSSpeechLog insertInManagedObjectContext:objectContext];
                    BSSpeechType* speechType = [BSSpeechType objectWithSpeechTypeName:speechTypeName inManagedObjectContext:objectContext];
                    [log setTimeMarkFromSpeechTimerModel:speechType];

                    log.oratorName = entry[@"oratorName"];
                    log.startTime = [NSDate dateWithTimeIntervalSinceReferenceDate:startTime];
                    startTime += [entry[@"elapsedTime"] doubleValue];
                    log.stopTime = [NSDate dateWithTimeIntervalSinceReferenceDate:startTime];
                    log.completed = NSBOOL(YES);
                    
                    startTime += 10 * 60;
                    [speechLogPreloaded addObject:log];
                }];
                *stop = YES;
            }
        }];
        speechLog = speechLogPreloaded;
    }
#endif
    
    if (speechLog.count > 0) {
        for (BSSpeechTimerModel* model in speechLog) {
            [self addSpeechTimer:model];
        }
        _loaded = YES;
    }
    
    return _loaded;
}

- (void) notifyReload
{    
	NSNotificationQueue* queue = [NSNotificationQueue defaultQueue];
	[queue
	 enqueueNotification:[NSNotification notificationWithName:BSSpeechHistoryLogicReloadHistoryNotification object:self userInfo:nil]
	 postingStyle:NSPostWhenIdle
	 coalesceMask:NSNotificationCoalescingOnName|NSNotificationCoalescingOnSender
	 forModes:nil
	 ];
}


-(NSString*) formattedHistoryLabelAtIndex:(NSUInteger) historyIndex
{
    NSDate* dateTitle = [self objectInHistoryLabelsAtIndex:historyIndex];
    
    NSCalendar* cal = [NSCalendar currentCalendar];
    const unsigned unitFlags = NSCalendarUnitYear | NSCalendarUnitMonth |  NSCalendarUnitDay;
    NSDateComponents* todayComps = [cal components:unitFlags fromDate:[NSDate date]];
    NSDateComponents* titleComps = [cal components:unitFlags fromDate:dateTitle];
    
    if (todayComps.day == titleComps.day && todayComps.month == titleComps.month && todayComps.year == titleComps.year) {
        return NSLocalizedString(@"Today",@"Relative date");
    } else {
        return [self.historyLabelDateFormatter stringFromDate:dateTitle];
    }
}


-(void) clearData
{
    _historyLabels = nil;
    _dailySpeechHistory = nil;
    _loaded  = NO;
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
	const unsigned unitFlags = NSCalendarUnitYear | NSCalendarUnitMonth |  NSCalendarUnitDay;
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

    NSUInteger __block insertIndex = bucket.count;
    NSDate* startTime = model.startTime;
    [bucket enumerateObjectsUsingBlock:^(BSSpeechLog* obj, NSUInteger idx, BOOL *stop) {
        if (obj == item) {
            insertIndex = NSNotFound; // don't insert
            *stop = YES;
        } else if ([startTime compare:obj.startTime] != NSOrderedDescending) {
            insertIndex = idx;
            *stop = YES;
        }
    }];
    if (insertIndex != NSNotFound) {
        [bucket insertObject:item atIndex:insertIndex];
    }
}


-(void) deleteAllHistoryItems
{
#if TARGET_OS_IPHONE
    NSMutableArray* objectsToRemove = [NSMutableArray arrayWithCapacity:self.dailySpeechHistory.count];
    for (NSArray* buckets in self.dailySpeechHistory) {
        for (NSManagedObject* obj in buckets) {
            [objectsToRemove addObject:obj];
        }
    }
    [self.dailySpeechHistory removeAllObjects];
    [self.historyLabels removeAllObjects];
#else
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    NSArray* objectsToRemove = [BSSpeechLog completedItemsInManagedObjectContext:objectContext];
#endif
    [self clearData];
    
    // TODO: add analytics for OS X as well
#if TARGET_OS_IPHONE
    [Flurry logEvent:BSAnalyticsBeaconClearSpeechHistory timed:NO];
#else
    [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconClearSpeechHistory content:@"" term:@""];
#endif

    for (NSManagedObject* obj in objectsToRemove) {
        NSManagedObjectContext* context = obj.managedObjectContext;
        [context deleteObject:obj];
    }
}


- (NSUInteger) countOfHistoryLabels
{
    [self loadData];
	return self.historyLabels.count;
}

- (NSDate*) objectInHistoryLabelsAtIndex:(NSUInteger) index
{
    [self loadData];
	return [self.historyLabels objectAtIndex:index];
}


- (NSUInteger) countOfSpeechTimersAtHistoryIndex:(NSUInteger) historyLabelIndex
{
    [self loadData];
	return [[self.dailySpeechHistory objectAtIndex:historyLabelIndex] count];
}


-(BSSpeechTimerModel*) speechTimerAtHindex:(NSUInteger) timerIndex atHistoryIndex:(NSUInteger) historyLabelIndex
{
    [self loadData];
    NSArray* dailySpeechHistory = self.dailySpeechHistory;
    if (historyLabelIndex < dailySpeechHistory.count) {
        NSArray* section = dailySpeechHistory[historyLabelIndex];
        if (timerIndex < section.count) {
            return section[timerIndex];
        }
    }
    return nil;
}


    

-(void) generateReportWithFactories:(NSDictionary<id,id<BSSpeechHistoryReportFactory>>*) factories completionHandler:(void(^) (NSDictionary<id,BSSpeechHistoryReport*>* reports, NSError* errorOrNil)) completionHandler
{
#if TARGET_OS_IPHONE
    [self loadData];
    NSMutableArray* itemsID = [NSMutableArray new];
    for (NSArray* buckets in self.dailySpeechHistory) {
        for (NSManagedObject* obj in buckets) {
            [itemsID addObject:obj.objectID];
        }
    }
#endif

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
        NSMutableDictionary* results = [NSMutableDictionary dictionaryWithCapacity:factories.count];
        [factories enumerateKeysAndObjectsUsingBlock:^(id  _Nonnull key, id<BSSpeechHistoryReportFactory>  _Nonnull factory, BOOL * _Nonnull stop) {
            BSSpeechHistoryReport* report = [factory newReportWithEntries:items];
            [report generate];
            [results setObject:report forKey:key];
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            completionHandler(results, nil);
        });
    }];
}


#pragma mark Notification Handlers


-(void) documentAvailable:(NSNotification*) notification
{
    [self clearData];
}



-(void) coreDataControllerStoresWillChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    [self clearData];
}


-(void) coreDataControllerStoresDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    [self notifyReload];
}


-(void) coreDataControllerDidMergeFromUbiquituousContentChanges:(NSNotification*) notification
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    if (!objectContext || [notification.object managedObjectContext] != objectContext) {
        return;
    }
    NSDictionary* userInfo = notification.userInfo;
    
    NSArray* insertedObjects  = [objectContext existingObjectsOfClass:[BSSpeechLog class] inCollection:userInfo[NSInsertedObjectsKey]];
    for (BSSpeechLog* obj in insertedObjects) {
        if (obj.completedValue) {
            [self clearData];
            return;
        }
    }
    
    if ([objectContext existingObjectsOfClass:[BSSpeechLog class] inCollection:userInfo[NSDeletedObjectsKey]]) {
        [self clearData];
        [self notifyReload];
        return;
    }
}

-(void) speechLogAdded:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    BSSpeechLog* speechLog = notification.userInfo[BSSpeechLogKey];
    if (speechLog) {
        [self addSpeechTimer:speechLog];
        [self notifyReload];
    }
}



#pragma mark Property Access

#if TARGET_OS_IPHONE
@synthesize historyLabels = _historyLabels;

-(NSMutableArray *)historyLabels
{
    if (!_historyLabels) {
        _historyLabels = [NSMutableArray new];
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


#pragma mark NSCoding


-(id)initWithCoder:(NSCoder *)aDecoder
{
    if (self = [super init]) {
        [self commonInit];
    }
    return self;
}

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    // nothing yet
}


#pragma mark NSObject

-(id)init
{
    if((self = [super init])) {
        [self commonInit];

    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}
@end


//
NSString* const BSSpeechHistoryLogicReloadHistoryNotification = @"BSSpeechHistoryLogicReloadHistoryNotification";

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechHistoryLogic)
