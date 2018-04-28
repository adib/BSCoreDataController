//
//  BSSpeechTimerLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import <Contacts/Contacts.h>
#import <AudioToolbox/AudioToolbox.h>

#if !TARGET_OS_IPHONE
#import <IOKit/pwr_mgt/IOPMLib.h>
#endif

#if TARGET_OS_IPHONE
#import "Flurry.h"
#endif

#import "BSAudioLightController.h"

#import "BSSpeechTimerDataController.h"

#import "SpeechTimerConstants.h"
#import "FoundationAdditions.h"
#import "BSSpeechTimerMemento.h"
#import "BSSpeechHistoryLogic.h"
#import "BSUserInterfaceDefaults.h"

#import "BSSpeechLog.h"
#import "BSSpeechType.h"

// the timer display doesn't need to know about import events because timers are not supposed to be shared.

NSString* const BSSpeechTimeFlagLocalNotificationKey = @"BSSpeechTimeFlagLocalNotificationKey";
NSString* const BSSpeechTimerLogicSpeechLogAddedNotification = @"BSSpeechTimerLogicSpeechLogAddedNotification";


@interface BSSpeechTimerLogic () <BSSpeechTimerMementoDelegate>

@property (nonatomic,strong) BSSpeechLog* currentTimerModel;

@property (nonatomic,weak) NSTimer* updateTimer;

@property (nonatomic) BOOL timeNotificationsScheduled;
@property (nonatomic,strong,readonly) CNContactStore* contactStore;

@property (nonatomic,strong) BSSpeechTimerMemento* memento;

@property (nonatomic,readonly) SystemSoundID markGreenSound;
@property (nonatomic,readonly) SystemSoundID markYellowSound;
@property (nonatomic,readonly) SystemSoundID markRedSound;
@property (nonatomic,readonly) SystemSoundID markBlinkSound;

@property (nonatomic, strong) NSData* archivedMemento;

@end


const float BSSpeechTimerLogicBuzzerDuration = 0.5;

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSAudioLightController)

@implementation BSSpeechTimerLogic {
    float _currentProgress;
    id<NSObject> _timerActivityToken;
}

-(void) commonInit
{
    _currentProgress = -1;

    NSNotificationCenter* defaultCenter = [NSNotificationCenter defaultCenter];
    
#if TARGET_OS_IPHONE
    [defaultCenter addObserver:self selector:@selector(applicationDidEnterBackground:) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [defaultCenter addObserver:self selector:@selector(applicationWillEnterForeground:) name:UIApplicationWillEnterForegroundNotification object:nil];
    [defaultCenter addObserver:self selector:@selector(didReceiveMemoryWarning:) name:UIApplicationDidReceiveMemoryWarningNotification object:nil];
#else
    [defaultCenter addObserver:self selector:@selector(applicationDidEnterBackground:) name:NSApplicationDidResignActiveNotification object:nil];
    [defaultCenter addObserver:self selector:@selector(applicationWillEnterForeground:) name:NSApplicationWillBecomeActiveNotification object:nil];
#endif // TARGET_OS_IPHONE
    
    [defaultCenter addObserver:self selector:@selector(coreDataControllerDidMergeFromUbiquituousContentChanges:) name:BSCoreDataControllerDidMergeFromUbiquitousContentChanges object:nil];
    [defaultCenter addObserver:self selector:@selector(coreDataControllerStoresWillChange:) name:BSCoreDataControllerStoresWillChangeNotification object:nil];
    [defaultCenter addObserver:self selector:@selector(coreDataControllerStoresDidChange:) name:BSCoreDataControllerStoresDidChangeNotification object:nil];
}


-(void) updateDisplay:(NSTimer*) timer
{
    BSSpeechTimerMemento* memento = self.memento;
	BSSpeechLog* model = self.speechLog;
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
        
        BSAudioLightController* audioLightController = [BSAudioLightController defaultInstance];
        const BSAudioLightItem allLightItems = BSAudioLightItemGreen | BSAudioLightItemYellow | BSAudioLightItemRed;
        
        NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
        BOOL alertSoundEnabled = [userDefaults boolForKey:BSSpeechTimerPrefKeyTimeMarkAlert];
        BOOL timeLightEnabled = [audioLightController enabled];

        // TODO: test this
        BOOL activatingLight = NO;
        switch (currentProgress) {
            case BSSpeechTimeMarkGreen:
                if (timeLightEnabled) {
                    [audioLightController audioLightItem:allLightItems setActive:NO];
                    [audioLightController audioLightItem:BSAudioLightItemGreen setActive:YES];
                } else if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markGreenSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkYellow:
                if (timeLightEnabled) {
                    [audioLightController audioLightItem:allLightItems setActive:NO];
                    [audioLightController audioLightItem:BSAudioLightItemYellow setActive:YES];
                } else if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markYellowSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkRed:
                if (timeLightEnabled) {
                    [audioLightController audioLightItem:allLightItems setActive:NO];
                    [audioLightController audioLightItem:BSAudioLightItemRed setActive:YES];
                } else if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markRedSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkBlink:
                if (timeLightEnabled) {
                    [audioLightController audioLightItem:allLightItems setActive:YES];
                } else if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markBlinkSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkStop:
                if (timeLightEnabled) {
                    [audioLightController audioLightItem:allLightItems | BSAudioLightItemBuzzer setActive:NO];
                }
                break;
            default: // nothing here
                break;
        }
        if (activatingLight && alertSoundEnabled && timeLightEnabled) {
            // sound buzzer
            [audioLightController audioLightItem:BSAudioLightItemBuzzer setActive:YES];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(BSSpeechTimerLogicBuzzerDuration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [audioLightController audioLightItem:BSAudioLightItemBuzzer setActive:NO];
            });
        }
	}
    
    // force re-calculate
    _currentProgress = -1;
    
    if (stateChanged) {
        memento.lastTimeMark = currentProgress;
    }
    
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerLogicUpdateTimerDisplayNotification object:self] postingStyle:NSPostWhenIdle];
}


-(void) keepAwake:(BOOL) awake
{
    NSProcessInfo* processInfo = [NSProcessInfo processInfo];
    if (awake && !_timerActivityToken) {
        _timerActivityToken = [processInfo beginActivityWithOptions:NSActivityIdleDisplaySleepDisabled|NSActivityUserInitiated reason:@"Speech Timing"];
    } else if(!awake && _timerActivityToken) {
        [processInfo endActivity:_timerActivityToken];
        _timerActivityToken = nil;
    }
    // Apparently having having an activity token may not be sufficient for some iPhone devices
    // When testing on Mark Aranovich's iPhone 4 on iOS 7.0.3, the screen locks even with the activity token set.
    // Although I couldn't repeat this, it's better safe than sorry and use idleTimerDisabled anyway.
#if TARGET_OS_IPHONE
    [UIApplication sharedApplication].idleTimerDisabled = awake;
#endif // TARGET_OS_IPHONE
}


-(void) scheduleTimer
{
    BSUserInterfaceDefaults* params  = [BSUserInterfaceDefaults defaultInstance];
    [self keepAwake:YES];
    [self.updateTimer invalidate];
    NSTimer* updateTimer = [NSTimer
						scheduledTimerWithTimeInterval:[params[@"timerIndicatorRefreshInterval"] doubleValue]
						target:self
						selector:@selector(updateDisplay:)
						userInfo:nil
						repeats:YES];
    if ([updateTimer respondsToSelector:@selector(setTolerance:)]) {
        [updateTimer setTolerance:[params[@"timerIndicatorRefreshToleranceInterval"] doubleValue]];
    }
    self.updateTimer = updateTimer;
}


-(void) pauseTimer
{
	[self.speechLog pauseTimer];
    [self keepAwake:NO];
}


-(void) saveTimerHistory
{
    BSSpeechLog* model = self.speechLog;
    model.completed = @YES;
    
    NSDictionary* userInfo = @{BSSpeechLogKey : model};
    [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerLogicSpeechLogAddedNotification object:self userInfo:userInfo];
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostWhenIdle];
}


-(void) resetTimer
{
    BSSpeechTimerMemento* memento = self.memento;
    memento.speechLog = nil;
    [[BSAudioLightController defaultInstance] reset];
}


-(void) updateTimerControlButtonLabels
{
    BSSpeechTimerMemento* memento = self.memento;
    BSSpeechLog* model = memento.speechLog;
    BSSpeechTimerControlButtonState greenButtonState = self.greenButtonState;
    BSSpeechTimerControlButtonState redButtonState = self.redButtonState;

	if (model != nil) {
		switch (model.timerState) {
			case BSSpeechTimerStateRunning:
                greenButtonState = BSSpeechTimerControlButtonStatePause;
                redButtonState = BSSpeechTimerControlButtonStateStop;
				break;
			case BSSpeechTimerStateStopped:
			case BSSpeechTimerStatePaused:
				if(!memento.timerStarted) {
                    greenButtonState = BSSpeechTimerControlButtonStateStart;
                    redButtonState = BSSpeechTimerControlButtonStateReset;
				} else {
                    greenButtonState = BSSpeechTimerControlButtonStateResume;
                    redButtonState = BSSpeechTimerControlButtonStateReset;
				}
				break;
			default:
				break;
		}
	} else {
        greenButtonState = BSSpeechTimerControlButtonStateStart;
        redButtonState = BSSpeechTimerControlButtonStateReset;
	}
    
    self.memento.greenButtonState = greenButtonState;
    self.memento.redButtonState = redButtonState;
	
    [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerLogicUpdateButtonTextsNotification object:self userInfo:nil];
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
    
#else
    NSUserNotificationCenter* userNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
    NSMutableArray* scheduledNotifications = [userNotificationCenter.scheduledNotifications mutableCopy];
    NSMutableIndexSet* toBeRemoved = [NSMutableIndexSet new];
    [scheduledNotifications enumerateObjectsUsingBlock:^(NSUserNotification*  notification, NSUInteger idx, BOOL *stop) {
        if ([notification.userInfo[BSSpeechTimeFlagLocalNotificationKey] boolValue]) {
            [toBeRemoved addIndex:idx];
        }
    }];
    [scheduledNotifications removeObjectsAtIndexes:toBeRemoved];
    userNotificationCenter.scheduledNotifications = scheduledNotifications;
#endif
    self.timeNotificationsScheduled = NO;
}



-(void)setOratorName:(NSString *)oratorName unifiedContactIdentifier:(NSString*)contactIdentifier
{
    DDLogDebug(@"orator name: %@ address book ID: %@",oratorName,contactIdentifier);
    BSSpeechLog* speechLog = self.speechLog;
    speechLog.oratorName = oratorName;
    BSSpeechTimerMemento* memento = self.memento;
    
    memento.lastOratorName = oratorName;
    if (contactIdentifier) {
        NSArray* keysToFetch = @[CNContactEmailAddressesKey];
        CNContactStore* contactStore = self.contactStore;
        NSError* contactFetchError = nil;
        CNContact* contact = [contactStore unifiedContactWithIdentifier:contactIdentifier keysToFetch:keysToFetch error:&contactFetchError];
        if (contact) {
            NSArray <CNLabeledValue<NSString *> *> *emailAddressValues = contact.emailAddresses;
            if (emailAddressValues) {
                NSMutableSet* emailAddresses = [NSMutableSet setWithCapacity:[emailAddressValues count]];
                for (CNLabeledValue* value in emailAddressValues) {
                    NSString* str = [value value];
                    if ([str isKindOfClass:[NSString class]]) {
                        [emailAddresses addObject:str];
                    }
                }
                DDLogDebug(@"emailAddresses: %@",emailAddresses);
                speechLog.oratorEmailAddresses = emailAddresses;
                memento.lastOratorEmailAddresses = emailAddresses;
            }
        } else if (contactFetchError) {
            DDLogWarn(@"Error fetching contact: %@",contactFetchError);
        }
    }
    
    NSNotificationQueue* nq = [NSNotificationQueue defaultQueue];
    [nq enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerLogicUpdateButtonTextsNotification object:self] postingStyle:NSPostWhenIdle];
}


-(BOOL) greenButtonPressed:(id) sender;
{
    BSSpeechTimerMemento* memento = self.memento;
    
    if (memento.speechType == nil) {
        // TODO: select speech type.
        DDLogDebug(@"Selecting speech type");
        return NO;
    }
    switch (self.speechLog.timerState) {
        case BSSpeechTimerStateStopped:
            [self.speechLog startTimer];
            [self scheduleTimer];
            memento.timerStarted = YES;
            memento.lastTimeMark = BSSpeechTimeMarkNone;
            // TODO: add analytics for OS X as well
#if TARGET_OS_IPHONE
        {
            NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];            
            NSMutableDictionary* eventParams = [NSMutableDictionary new];
            eventParams[BSAnalyticsParameterTimeLightEnabled] = NSBOOL([userDefaults boolForKey:BSAudioLightEnabledPrefKey]);
            [Flurry logEvent:BSAnalyticsBeaconSpeechTimingSession withParameters:eventParams timed:YES];
        }
#else
            [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconSpeechTimingSession content:@"" term:@"timing-start"];
#endif
            break;
        case BSSpeechTimerStateRunning:
            // pause
            [self pauseTimer];
            break;
        case BSSpeechTimerStatePaused:
            if (!memento.timerStarted) {
                // re-set
                [self resetTimer];
            }
            // resume
            [self.speechLog startTimer];
            [self scheduleTimer];
            memento.timerStarted = YES;
            break;
        default:
            break;
    }
	[self updateDisplay:nil];
	[self updateTimerControlButtonLabels];
    [self clearTimerNotifications];
    
    // save after user action.
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostWhenIdle];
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
            // TODO: add analytics for OS X as well
#if TARGET_OS_IPHONE
            [Flurry logEvent:BSAnalyticsBeaconSpeechTimingSession timed:YES];
            [Flurry endTimedEvent:BSAnalyticsBeaconSpeechTimingSession withParameters:nil];
#else
            [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconSpeechTimingSession content:@"" term:@"timing-end"];
#endif
			break;
		case BSSpeechTimerStatePaused:
			if (memento.timerStarted) {
				[self saveTimerHistory];
			}
			// fall through
		case BSSpeechTimerStateStopped:
			[self.updateTimer invalidate];
			self.updateTimer = nil;
            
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
    
    // save after user action.
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostWhenIdle];
    return YES;
}



#pragma mark Notification Handlers

-(void) applicationDidEnterBackground:(NSNotification*) notification
{
    DDLogDebug(@"Enter background");
    BSSpeechTimerModel* model = self.currentTimerModel;
    if (model.timerState == BSSpeechTimerStateRunning) {
#if TARGET_OS_MAC && !TARGET_OS_IPHONE
        NSUserNotificationCenter* userNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
        NSMutableArray __block* localNotifications = nil;
#endif
        void (^scheduleLocalNotification)(NSDate* fireDate,NSString* alertBody) = ^(NSDate* fireDate,NSString* alertBody){
#if TARGET_OS_IPHONE
            UILocalNotification* alarm = [UILocalNotification new];
            alarm.soundName = @"pop.aif";
            alarm.applicationIconBadgeNumber = 1;
            alarm.fireDate = fireDate;
            alarm.alertBody = alertBody;
            alarm.userInfo = @{BSSpeechTimeFlagLocalNotificationKey: @YES};
            [[UIApplication sharedApplication] scheduleLocalNotification:alarm];
#else
            NSUserNotification* alarm = [NSUserNotification new];
            alarm.soundName = @"pop.aif";
            alarm.deliveryDate = fireDate;
            alarm.title = alertBody;
            // TODO: display speech info in subtitle?
            alarm.userInfo = @{BSSpeechTimeFlagLocalNotificationKey: @YES};
            
            if (!localNotifications) {
                localNotifications = [NSMutableArray arrayWithArray:userNotificationCenter.scheduledNotifications];
            }
            [localNotifications addObject:alarm];
#endif
            self.timeNotificationsScheduled = YES;
        };
        if (!self.timeNotificationsScheduled) {
            DDLogDebug(@"Scheduling timer notification.");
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
            
#if TARGET_OS_MAC && !TARGET_OS_IPHONE
            if (localNotifications) {
                userNotificationCenter.scheduledNotifications = localNotifications;
            }
#endif
        }
    }
}


-(void) applicationWillEnterForeground:(NSNotification*) notification
{
    DDLogDebug(@"Enter foreground");
    [self clearTimerNotifications];
}


-(void) coreDataControllerStoresWillChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    NSData* archivedMemento = [NSKeyedArchiver archivedDataWithRootObject:self.memento];
    if (archivedMemento) {
        // archive the memento
        self.archivedMemento = archivedMemento;
        self.memento = nil;
    }
}


-(void) coreDataControllerStoresDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    NSData* archivedMemento = self.archivedMemento;
    if (archivedMemento) {
        BSSpeechTimerMemento* memento = [NSKeyedUnarchiver unarchiveObjectWithData:archivedMemento];
        if ([memento isKindOfClass:[BSSpeechTimerMemento class]]) {
            self.memento = memento;
            self.archivedMemento = nil;
            [self updateDisplay:nil];
        }
    }
}


-(void) coreDataControllerDidMergeFromUbiquituousContentChanges:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    // TODO
    // probably nothing here since we don't merge timer states from other devices.
}


-(void) didReceiveMemoryWarning:(NSNotification*) notification
{
    [self cleanupSystemSounds];
    [self cleanupAddressBook];
}


#pragma mark Various Logic

-(void)wakeUp
{
    if (self.memento.timerStarted && !self.updateTimer) {
        [self scheduleTimer];
    }
    [self updateTimerControlButtonLabels];
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerLogicUpdateTimerDisplayNotification object:self] postingStyle:NSPostASAP];
}

-(void) cleanupSystemSounds
{
    if (_markGreenSound) {
        AudioServicesDisposeSystemSoundID(_markGreenSound);
        _markGreenSound = 0;
    }
    if (_markYellowSound) {
        AudioServicesDisposeSystemSoundID(_markYellowSound);
        _markYellowSound = 0;
    }
    if (_markRedSound) {
        AudioServicesDisposeSystemSoundID(_markRedSound);
        _markRedSound = 0;
    }
    if (_markBlinkSound) {
        AudioServicesDisposeSystemSoundID(_markBlinkSound);
        _markBlinkSound = 0;
    }
}

-(void) cleanupAddressBook
{
    _contactStore = nil;
}

-(BOOL)timerStarted
{
    return self.memento.timerStarted;
}

#pragma mark NSObject

-(id)init
{
    if (self = [super init]) {
        [self commonInit];
    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    [self cleanupSystemSounds];
    [self cleanupAddressBook];
    
    if (_timerActivityToken) {
        [[NSProcessInfo processInfo] endActivity:_timerActivityToken];
        _timerActivityToken = nil;
    }
}

#pragma mark Property Access

@synthesize memento = _memento;

-(BSSpeechTimerMemento *)memento
{
    if (!_memento) {
        _memento = [BSSpeechTimerMemento new];
        _memento.delegate = self;
    }
    return _memento;
}


-(void)setMemento:(BSSpeechTimerMemento *)memento
{
    _memento = memento;
    _memento.delegate = self;
}


-(BSSpeechTimerControlButtonState)greenButtonState
{
    return self.memento.greenButtonState;
}

-(BSSpeechTimerControlButtonState)redButtonState
{
    return self.memento.redButtonState;
}

-(BSSpeechLog *)speechLog
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    // during state restoration, the object context may not exist yet
    if (objectContext) {
        BSSpeechTimerMemento* memento = self.memento;
        BSSpeechLog* speechLog = memento.speechLog;
        if (!speechLog) {
            speechLog = [BSSpeechLog insertInManagedObjectContext:self.managedObjectContext];
            memento.speechLog = speechLog;
            BSSpeechType* selectedSpeechType = memento.speechType;
            if (selectedSpeechType) {
                [speechLog setTimeMarkFromSpeechTimerModel:selectedSpeechType];
            }
            speechLog.oratorName = memento.lastOratorName;
            speechLog.oratorEmailAddresses = memento.lastOratorEmailAddresses;
        }
        return speechLog;
    } else {
        DDLogDebug(@"Empty object context");
    }
    return nil;
}

-(BOOL)showTimeSeparator
{
    if (!self.memento.timerStarted) {
        return NO;
    } else {
        // use the current time so that it keeps blinking
        NSTimeInterval currentTime = [NSDate timeIntervalSinceReferenceDate];
        NSTimeInterval intTime;
        NSTimeInterval fracTime = modf(currentTime,&intTime);
        return fracTime <= 0.5;
    }
}

-(NSTimeInterval)displayedTime
{
    return self.speechLog.currentTime;
}

-(float)currentProgress
{
    if (_currentProgress == -1) {
        BSSpeechLog* model = self.speechLog;
        if (model) {
            NSTimeInterval maxTime = [model timeMark:BSSpeechTimeMarkBlink];
            NSTimeInterval curTime = model.currentTime;
            _currentProgress = (float) (curTime / maxTime);
        }
    }
    return _currentProgress;
}



-(void)setSpeechType:(BSSpeechType *)speechType
{
    [self willChangeValueForKey:@"speechType"];
    self.memento.speechType = speechType;
    [self didChangeValueForKey:@"speechType"];
    [self.speechLog setTimeMarkFromSpeechTimerModel:speechType];
    NSNotificationQueue* nq = [NSNotificationQueue defaultQueue];
    [nq enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerLogicUpdateButtonTextsNotification object:self] postingStyle:NSPostWhenIdle];
    [nq enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:self] postingStyle:NSPostWhenIdle];
}

-(BSSpeechType *)speechType
{
    return self.memento.speechType;
}


@synthesize markGreenSound = _markGreenSound;

-(SystemSoundID)markGreenSound
{
    if (!_markGreenSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"mark-green" withExtension:@"wav"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markGreenSound = snd;
        }
    }
    return _markGreenSound;
}

@synthesize markYellowSound = _markYellowSound;

-(SystemSoundID)markYellowSound
{
    if (!_markYellowSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"mark-yellow" withExtension:@"wav"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markYellowSound = snd;
        }
    }
    return _markYellowSound;
}

@synthesize markRedSound = _markRedSound;

-(SystemSoundID)markRedSound
{
    if (!_markRedSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"mark-red" withExtension:@"wav"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markRedSound = snd;
        }
    }
    return _markRedSound;
}


@synthesize markBlinkSound = _markBlinkSound;

-(SystemSoundID)markBlinkSound
{
    if (!_markBlinkSound) {
        NSURL* sndURL = [[NSBundle mainBundle] URLForResource:@"alarm" withExtension:@"aif"];
        SystemSoundID snd = 0;
        OSStatus status = AudioServicesCreateSystemSoundID((__bridge CFURLRef) sndURL, &snd);
        if (status == 0) {
            _markBlinkSound = snd;
        }
    }
    return _markBlinkSound;
}


@synthesize contactStore = _contactStore;

-(CNContactStore *)contactStore {
    if (!_contactStore) {
        _contactStore = [CNContactStore new];
    }
    return _contactStore;
}

#pragma mark NSCoding

-(void)encodeWithCoder:(NSCoder *)coder
{
    [coder encodeObject:self.memento forKey:@"speechTimerLogicMemento"];
}


-(id)initWithCoder:(NSCoder *)coder
{
    if (!(self = [super init])) {
        return nil;
    }
    [self commonInit];
    self.memento = [coder decodeObjectForKey:@"speechTimerLogicMemento"];
    return self;
}

@end

#if !TARGET_OS_IPHONE

void BSTimerControlButtonUpdateState(NSButton* button,BSSpeechTimerControlButtonState state)
{
    NSString* imageName = nil;
    switch (state) {
        case BSSpeechTimerControlButtonStateStart:
            [button setTitle:NSLocalizedString(@"Start",@"Button Label")];
            imageName = @"BSPlayButtonTemplate";
            break;
        case BSSpeechTimerControlButtonStateStop:
            [button setTitle:NSLocalizedString(@"Stop",@"Button Label")];
            imageName = @"BSStopButtonTemplate";
            break;
        case BSSpeechTimerControlButtonStatePause:
            [button setTitle:NSLocalizedString(@"Pause",@"Button Label")];
            imageName = @"BSPauseButtonTemplate";
            break;
        case BSSpeechTimerControlButtonStateResume:
            [button setTitle:NSLocalizedString(@"Resume",@"Button Label")];
            imageName = @"BSResumeButtonTemplate";
            break;
        case BSSpeechTimerControlButtonStateReset:
            [button setTitle:NSLocalizedString(@"Reset",@"Button Label")];
            imageName = @"BSResetButtonTemplate";
            break;
        default:
            [button setTitle:@""];
            break;
    }
    if (imageName) {
        [button setImage:[NSImage imageNamed:imageName]];
        if (NSAppKitVersionNumber >= NSAppKitVersionNumber10_12) {
            [button setImagePosition:NSImageLeading];
        } else {
            [button setImagePosition:NSImageLeft];
        }
    } else {
        [button setImage:nil];
    }
}
#endif


NSString* const BSSpeechTimerLogicUpdateTimerDisplayNotification = @"BSSpeechTimerLogicUpdateTimerDisplayNotification";
NSString* const BSSpeechTimerLogicUpdateButtonTextsNotification = @"BSSpeechTimerLogicUpdateButtonTextsNotification";
NSString* const BSSpeechTimerLogicUpdateTimeMarkNotification = @"BSSpeechTimerLogicUpdateTimeMarkNotification";
NSString* const BSSpeechTimerLogicUpdateTimerLightsTextNotification = @"BSSpeechTimerLogicUpdateTimerLightsTextNotification";
NSString* const BSSpeechTimerLogicSpeechTypeRequiredNotification = @"BSSpeechTimerLogicSpeechTypeRequiredNotification";

NSString* const BSSpeechTimerShowFlagNotification = @"BSSpeechTimerShowFlagNotification";


NSString* const BSSpeechTimerLogicCurrentTimeMarkKey = @"BSSpeechTimerLogicCurrentTimeMarkKey";
NSString* const BSSpeechTimerLogicPreviousTimeMarkKey = @"BSSpeechTimerLogicPreviousTimeMarkKey";


//NSString* const BSSpeechTimerLogicOratorNameTextKey = @"BSSpeechTimerLogicOratorNameTextKey";
//NSString* const BSSpeechTimerLogicSpeechTypeTextKey = @"BSSpeechTimerLogicSpeechTypeTextKey";

//NSString* const BSSpeechTimerLogicDisplayTimeKey = @"BSSpeechTimerLogicDisplayTimeKey";
//NSString* const BSSpeechTimerLogicShowTimeSeparatorKey = @"BSSpeechTimerLogicShowTimeSeparatorKey";

//NSString* const BSSpeechTimerLogicProgressValueKey = @"BSSpeechTimerLogicProgressValueKey";

