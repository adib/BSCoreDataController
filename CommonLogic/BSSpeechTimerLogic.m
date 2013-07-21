//
//  BSSpeechTimerLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSSpeechTimerMemento.h"

#import "BSSpeechLog.h"
#import "BSSpeechType.h"

#import "BSSpeechTimerLogic.h"

NSString* const BSSpeechTimeFlagLocalNotificationKey = @"BSSpeechTimeFlagLocalNotificationKey";

@interface BSSpeechTimerLogic ()

@property (nonatomic,strong) BSSpeechLog* currentTimerModel;

#if TARGET_OS_IPHONE
@property (nonatomic) BOOL timeNotificationsScheduled;
#endif //TARGET_OS_IPHONE

@end

@implementation BSSpeechTimerLogic

-(void) refreshDisplays
{
    // TODO: send out notifications to refresh the displays as according to the memento
}

-(id)init
{
    if (self = [super init]) {
        NSNotificationCenter* defaultCenter = [NSNotificationCenter defaultCenter];

#if TARGET_OS_IPHONE
        [defaultCenter addObserver:self selector:@selector(applicationDidEnterBackground:) name:UIApplicationDidEnterBackgroundNotification object:nil];
        [defaultCenter addObserver:self selector:@selector(applicationWillEnterForeground:) name:UIApplicationWillEnterForegroundNotification object:nil];
#endif // TARGET_OS_IPHONE
        
    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


#if TARGET_OS_IPHONE

-(void) clearTimerNotifications
{
    UIApplication* app = [UIApplication sharedApplication];
    
    NSArray* scheduled = [app scheduledLocalNotifications];
    NSMutableArray* toBeRemoved = [NSMutableArray arrayWithCapacity:scheduled.count];
    
    // collect all notifications to be removed so we don't modify the array while iterating it
    for (UILocalNotification* obj in scheduled) {
        NSDictionary* userInfo = obj.userInfo;
        if ([[userInfo objectForKey:BSSpeechTimeFlagLocalNotificationKey] boolValue]) {
            [toBeRemoved addObject:obj];
        }
    }
    
    for (UILocalNotification* obj in toBeRemoved) {
        [app cancelLocalNotification:obj];
    }
    
    self.timeNotificationsScheduled = NO;
}

-(void) applicationDidEnterBackground:(NSNotification*) notification
{
    BSDebugLog(@"Enter background");
    BSSpeechTimerModel* model = self.currentTimerModel;
    if (model.timerState == BSSpeechTimerStateRunning) {
        UIApplication* app = [UIApplication sharedApplication];
        void (^scheduleLocalNotification)() = ^(NSDate* fireDate,NSString* alertBody){
            UILocalNotification* alarm = [UILocalNotification new];
            alarm.soundName = @"pop.aif";
            alarm.applicationIconBadgeNumber = 1;
            alarm.fireDate = fireDate;
            alarm.alertBody = alertBody;
            alarm.userInfo = @{BSSpeechTimeFlagLocalNotificationKey: @YES};
            [app scheduleLocalNotification:alarm];
            self.timeNotificationsScheduled = YES;
        };
        if (!self.timeNotificationsScheduled) {
            BSDebugLog(@"Scheduling timer notification.");
            NSDate* greenTime = [model nextGreenTime];
            if (greenTime) {
                scheduleLocalNotification(greenTime,NSLocalizedString(@"Green time elapsed", @"Speech time flag notification"));
            }
            
            NSDate* yellowTime = [model nextYellowTime];
            if (yellowTime) {
                scheduleLocalNotification(yellowTime,NSLocalizedString(@"Yellow time elapsed", @"Speech time flag notification"));
            }
            
            
            NSDate* redTime = [model nextRedTime];
            if (redTime) {
                scheduleLocalNotification(redTime,NSLocalizedString(@"Red time elapsed", @"Speech time flag notification"));
            }
            
            NSDate* blinkTime = [model nextBlinkTime];
            if (blinkTime) {
                scheduleLocalNotification(blinkTime,NSLocalizedString(@"Blink time elapsed", @"Speech time flag notification"));
            }
            
            NSDate* stopTime = [model nextStopTime];
            if (stopTime) {
                scheduleLocalNotification(stopTime,NSLocalizedString(@"Maximum timer value exceeded", @"Speech time flag notification"));
            }
        }
    }
}

-(void) applicationWillEnterForeground:(NSNotification*) notification
{
    BSDebugLog(@"Enter foreground");
    [self clearTimerNotifications];
}

#endif // TARGET_OS_IPHONE


-(void) greenButtonPressed:(id) sender;
{
    // TODO
}

-(void) redButtonPressed:(id) sender;
{
    // TODO
}


-(void)selectSpeechType:(BSSpeechType *)speechType
{
    self.memento.speechType = speechType;
    if (speechType) {
        NSDictionary* userInfo = @{
            BSSpeechTimerLogicSpeechTypeTextKey: BSNotNilString(speechType.speechTypeName)
        };
        [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerLogicUpdateSpeechTypeTextNotification object:self userInfo:userInfo];
    }
}

-(BSSpeechType *)selectedSpeechType
{
    return self.memento.speechType;
}

#pragma mark Property Access

@synthesize memento = _memento;

-(BSSpeechTimerMemento *)memento
{
    if (!_memento) {
        _memento = [BSSpeechTimerMemento new];
    }
    return _memento;
}

-(NSManagedObjectContext *)managedObjectContext
{
    return self.memento.managedObjectContext;
}
@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerLogic)


NSString* const BSSpeechTimerLogicUpdateTimerDisplayTextNotification = @"BSSpeechTimerLogicUpdateTimerDisplayTextNotification";
NSString* const BSSpeechTimerLogicUpdateButtonTextsNotification = @"BSSpeechTimerLogicUpdateButtonTextsNotification";
NSString* const BSSpeechTimerLogicUpdateTimeMarkNotification = @"BSSpeechTimerLogicUpdateTimeMarkNotification";
NSString* const BSSpeechTimerLogicUpdateTimerLightsTextNotification = @"BSSpeechTimerLogicUpdateTimerLightsTextNotification";
NSString* const BSSpeechTimerLogicUpdateSpeechTypeTextNotification = @"BSSpeechTimerLogicUpdateSpeechTypeTextNotification";

NSString* const BSSpeechTimerLogicRedButtonTextKey = @"BSSpeechTimerLogicRedButtonTextKey";
NSString* const BSSpeechTimerLogicGreenButtonTextKey = @"BSSpeechTimerLogicGreenButtonTextKey";

NSString* const BSSpeechTimerLogicCurrentTimeMarkKey = @"BSSpeechTimerLogicCurrentTimeMarkKey";
NSString* const BSSpeechTimerLogicPreviousTimeMarkKey = @"BSSpeechTimerLogicPreviousTimeMarkKey";

NSString* const BSSpeechTimerLogicGreenLightTextKey = @"BSSpeechTimerLogicGreenLightTextKey";
NSString* const BSSpeechTimerLogicYellowLightTextKey = @"BSSpeechTimerLogicYellowLightTextKey";
NSString* const BSSpeechTimerLogicRedLightTextKey = @"BSSpeechTimerLogicRedLightTextKey";

NSString* const BSSpeechTimerLogicOratorNameTextKey = @"BSSpeechTimerLogicOratorNameTextKey";
NSString* const BSSpeechTimerLogicSpeechTypeTextKey = @"BSSpeechTimerLogicSpeechTypeTextKey";
