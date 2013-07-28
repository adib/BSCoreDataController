//
//  BSSpeechTimerLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSSpeechTimerMemento.h"
#import "BSSpeechHistoryLogic.h"

#import "BSSpeechLog.h"
#import "BSSpeechType.h"

#import "BSSpeechTimerLogic.h"

NSString* const BSSpeechTimeFlagLocalNotificationKey = @"BSSpeechTimeFlagLocalNotificationKey";

@interface BSSpeechTimerLogic ()

@property (nonatomic,strong) BSSpeechLog* currentTimerModel;

@property (nonatomic,weak) NSTimer* updateTimer;

@property (nonatomic) BOOL timeNotificationsScheduled;

@end

@implementation BSSpeechTimerLogic


-(void) updateDisplay:(NSTimer*) timer
{
    BSSpeechTimerMemento* memento = self.memento;
	BSSpeechLog* model = memento.speechLog;
	BSSpeechTimeMark currentProgress = model.currentTimeMark;
	BOOL stateChanged = currentProgress != memento.lastTimeMark;
    
	if (stateChanged) {
        NSDictionary* updateTimeMarkInfo = @{
                                             BSSpeechTimerLogicPreviousTimeMarkKey: @(memento.lastTimeMark),
                                             BSSpeechTimerLogicCurrentTimeMarkKey : @(currentProgress)
                                             };
        [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerLogicUpdateTimeMarkNotification object:self userInfo:updateTimeMarkInfo];
        if (currentProgress == BSSpeechTimeMarkStop) {
            [self pauseTimer];
            memento.timerStarted = NO;
            [self saveTimerHistory];
            [self updateTimerControlButtonLabels];
            [timer invalidate];
        }
	}
	
    float maxTime = [model timeMark:BSSpeechTimeMarkBlink];
	float curTime = model.currentTime;
	
	CFAbsoluteTime now = CFAbsoluteTimeGetCurrent ();
	double intTime;
	double fracTime;
    fracTime = modf(now,&intTime);
    
    NSDictionary* updateDisplayInfo = @{
                                        BSSpeechTimerLogicShowTimeSeparatorKey : @(memento.timerStarted &&  fracTime <= 0.5f),
                                        BSSpeechTimerLogicDisplayTimeKey : @(curTime),
                                        BSSpeechTimerLogicProgressValueKey : @(curTime / maxTime)
                                        };
    
    [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerLogicUpdateTimerDisplayNotification object:self userInfo:updateDisplayInfo];
    
    if (stateChanged) {
        memento.lastTimeMark = currentProgress;
    }
}


-(void) keepAwake:(BOOL) awake
{
#if TARGET_OS_IPHONE
	[UIApplication sharedApplication].idleTimerDisabled = awake;
#else
    // TODO: set power assertion on Mac
#endif
}


-(void) refreshDisplays
{
    // TODO: send out notifications to refresh the displays as according to the memento
}


-(void) scheduleTimer
{
    [self keepAwake:YES];
    [self.updateTimer invalidate];
	self.updateTimer = [NSTimer
						scheduledTimerWithTimeInterval:0.1
						target:self
						selector:@selector(updateDisplay:)
						userInfo:nil
						repeats:YES];
}


-(void) pauseTimer
{
	[self.memento.speechLog pauseTimer];
    [self keepAwake:NO];
}


-(void) saveTimerHistory
{
    // TODO
	//[speechHistory addSpeechTimer:memento.timerModel];
    BSSpeechTimerMemento* memento = self.memento;
    BSSpeechLog* model = memento.speechLog;
    model.completed = @YES;
    memento.speechLog = nil;
    [[BSSpeechHistoryLogic defaultInstance] addSpeechTimer:model];
}


-(void) resetTimer
{
    BSSpeechTimerMemento* memento = self.memento;
    BSSpeechLog* log = memento.speechLog;
    if (!log) {
        log = [BSSpeechLog insertInManagedObjectContext:self.managedObjectContext];
        memento.speechLog = log;
    }
    [log setTimeMarkFromSpeechTimerModel:memento.speechType];
    [log resetTimer];
    memento.speechLog = log;
}


-(void) updateTimerControlButtonLabels
{
    BSSpeechTimerMemento* memento = self.memento;
    BSSpeechLog* model = memento.speechLog;
	NSString* startButtonLabel = nil;
	NSString* resetButtonLabel = nil;
    NSMutableDictionary* notificationInfo = [NSMutableDictionary new];

	if (model != nil) {
		switch (model.timerState) {
			case BSSpeechTimerStateRunning:
				startButtonLabel = NSLocalizedString(@"Pause",@"Start button label");
				resetButtonLabel = NSLocalizedString(@"Stop",@"Reset button label");
				break;
			case BSSpeechTimerStateStopped:
			case BSSpeechTimerStatePaused:
				if(!memento.timerStarted) {
					startButtonLabel = NSLocalizedString(@"Start",@"Start button label");
					resetButtonLabel = NSLocalizedString(@"Reset",@"Reset button label");
				} else {
					startButtonLabel = NSLocalizedString(@"Resume",@"Start button label");
					resetButtonLabel = NSLocalizedString(@"Reset",@"Reset button label");
				}
				break;
			default:
				break;
		}
		
		NSString* orator = model.oratorName;
        if (orator) {
            notificationInfo[BSSpeechTimerLogicOratorNameTextKey] = orator;
        }
        NSString* speechType = model.speechTypeName;
        if (speechType) {
            notificationInfo[BSSpeechTimerLogicSpeechTypeTextKey] = speechType;
        }
	} else {
		startButtonLabel = NSLocalizedString(@"Start",@"Start button label");
		resetButtonLabel = NSLocalizedString(@"Reset",@"Reset button label");
		//NSString* speechTypeLabel = NSLocalizedString(@"Speech Type",@"Speech type button label");
	}
    
    if (startButtonLabel) {
        notificationInfo[BSSpeechTimerLogicGreenButtonTextKey] = startButtonLabel;
    }
    if (resetButtonLabel) {
        notificationInfo[BSSpeechTimerLogicRedButtonTextKey] = resetButtonLabel;
    }
	
    [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerLogicUpdateButtonTextsNotification object:self userInfo:notificationInfo];
}





-(void) clearTimerNotifications
{
#if TARGET_OS_IPHONE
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
#else
    // TODO: clear notifications for OS X NSUserNotification
#endif
}

#if TARGET_OS_IPHONE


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


-(BOOL) greenButtonPressed:(id) sender;
{
    BSSpeechTimerMemento* memento = self.memento;
    
    if (memento.speechType == nil) {
        // TODO: select speech type.
        BSDebugLog(@"Selecting speech type");
        return NO;
    }
    if (!memento.speechLog) {
        // start timer.
        [self resetTimer];
        BSSpeechLog* timerModel = memento.speechLog;
        [timerModel startTimer];
        memento.timerStarted = YES;
        memento.lastTimeMark = BSSpeechTimeMarkNone;
        [self scheduleTimer];
    } else {
        BSSpeechLog* timerModel = memento.speechLog;
        switch (timerModel.timerState) {
            case BSSpeechTimerStateRunning:
                // pause
                [self pauseTimer];
                break;
            case BSSpeechTimerStateStopped:
            case BSSpeechTimerStatePaused:
                if (!memento.timerStarted) {
                    // re-start
                    [self resetTimer];
                    [self scheduleTimer];
                    //[self showSpeechFlagButton:YES animated:NO];
                }
                // start or resume
                
                memento.timerStarted = YES;
                memento.lastTimeMark = BSSpeechTimeMarkNone;
                [timerModel startTimer];
                break;
            default:
                break;
        }
    }
	[self updateDisplay:nil];
	[self updateTimerControlButtonLabels];
    
    [self clearTimerNotifications];
    return YES;
}


-(BOOL) redButtonPressed:(id) sender;
{
    // TODO
    BSSpeechTimerMemento* memento = self.memento;
    BSSpeechLog* timerModel = memento.speechLog;
	if (memento.speechType == nil) {
		return NO;
	}
	switch (timerModel.timerState) {
		case BSSpeechTimerStateRunning:
			// stop
			[self pauseTimer];
			memento.timerStarted = NO;
			[self saveTimerHistory];
			// animation still flickers with iphone OS 2.2
			//[self showSpeechFlagButton:NO animated:NO];
            
			break;
		case BSSpeechTimerStatePaused:
			if (memento.timerStarted) {
				[self saveTimerHistory];
			}
			// fall through
		case BSSpeechTimerStateStopped:
			[self.updateTimer invalidate];
			self.updateTimer = nil;
            
			// animation still flickers with iphone OS 2.2
			//[self showSpeechFlagButton:NO animated:NO];
			
			
			// put the persist call here since it's OK to take a longer time to stop.
			//[speechHistory persist];
			[self resetTimer];
			memento.timerStarted = NO;
            [self keepAwake:NO];
			break;
		default:
			break;
	}
	[self updateDisplay:nil];
	[self updateTimerControlButtonLabels];
    [self clearTimerNotifications];
    return YES;
}


-(void)selectSpeechType:(BSSpeechType *)speechType
{
    self.memento.speechType = speechType;
    if (speechType) {
        NSMutableDictionary* userInfo = [NSMutableDictionary new];
        if (speechType.speechTypeName) {
            userInfo[BSSpeechTimerLogicSpeechTypeTextKey] = speechType.speechTypeName;
        }
        
        userInfo[BSSpeechTimerLogicGreenLightTextKey] = speechType.timeMarkGreenLabel;
        userInfo[BSSpeechTimerLogicYellowLightTextKey] = speechType.timeMarkYellowLabel;
        userInfo[BSSpeechTimerLogicRedLightTextKey] = speechType.timeMarkRedLabel;
        
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc postNotificationName:BSSpeechTimerLogicUpdateButtonTextsNotification object:self userInfo:userInfo];
        [nc postNotificationName:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:self userInfo:userInfo];
    }
}


-(BSSpeechType *)selectedSpeechType
{
    return self.memento.speechType;
}

#pragma mark NSObject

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


NSString* const BSSpeechTimerLogicUpdateTimerDisplayNotification = @"BSSpeechTimerLogicUpdateTimerDisplayNotification";
NSString* const BSSpeechTimerLogicUpdateButtonTextsNotification = @"BSSpeechTimerLogicUpdateButtonTextsNotification";
NSString* const BSSpeechTimerLogicUpdateTimeMarkNotification = @"BSSpeechTimerLogicUpdateTimeMarkNotification";
NSString* const BSSpeechTimerLogicUpdateTimerLightsTextNotification = @"BSSpeechTimerLogicUpdateTimerLightsTextNotification";
NSString* const BSSpeechTimerLogicSpeechTypeRequiredNotification = @"BSSpeechTimerLogicSpeechTypeRequiredNotification";

NSString* const BSSpeechTimerLogicRedButtonTextKey = @"BSSpeechTimerLogicRedButtonTextKey";
NSString* const BSSpeechTimerLogicGreenButtonTextKey = @"BSSpeechTimerLogicGreenButtonTextKey";

NSString* const BSSpeechTimerLogicCurrentTimeMarkKey = @"BSSpeechTimerLogicCurrentTimeMarkKey";
NSString* const BSSpeechTimerLogicPreviousTimeMarkKey = @"BSSpeechTimerLogicPreviousTimeMarkKey";

NSString* const BSSpeechTimerLogicGreenLightTextKey = @"BSSpeechTimerLogicGreenLightTextKey";
NSString* const BSSpeechTimerLogicYellowLightTextKey = @"BSSpeechTimerLogicYellowLightTextKey";
NSString* const BSSpeechTimerLogicRedLightTextKey = @"BSSpeechTimerLogicRedLightTextKey";

NSString* const BSSpeechTimerLogicOratorNameTextKey = @"BSSpeechTimerLogicOratorNameTextKey";
NSString* const BSSpeechTimerLogicSpeechTypeTextKey = @"BSSpeechTimerLogicSpeechTypeTextKey";

NSString* const BSSpeechTimerLogicDisplayTimeKey = @"BSSpeechTimerLogicDisplayTimeKey";
NSString* const BSSpeechTimerLogicShowTimeSeparatorKey = @"BSSpeechTimerLogicShowTimeSeparatorKey";

NSString* const BSSpeechTimerLogicProgressValueKey = @"BSSpeechTimerLogicProgressValueKey";

