//
//  BSSpeechTimerLogic.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import <Contacts/Contacts.h>
#import <AudioToolbox/AudioToolbox.h>
#import <UserNotifications/UserNotifications.h>

#if !TARGET_OS_IPHONE
#import <IOKit/pwr_mgt/IOPMLib.h>
#endif

#if TARGET_OS_IPHONE
#import "Flurry.h"
#endif


#import "BSSpeechTimerDataController.h"

#import "SpeechTimerConstants.h"
#import "FoundationAdditions.h"
#import "BSSpeechTimerMemento.h"
#import "BSSpeechHistoryLogic.h"
#import "BSUserInterfaceDefaults.h"

#import "BSSpeechLog.h"
#import "BSSpeechType.h"

typedef enum {
    BSSpeechTimerLogicUpdateModeForeground,
    BSSpeechTimerLogicUpdateModeBackground
} BSSpeechTimerLogicUpdateMode;

// the timer display doesn't need to know about import events because timers are not supposed to be shared.

NSString* const BSSpeechTimeFlagLocalNotificationKey = @"BSSpeechTimeFlagLocalNotificationKey";
NSString* const BSSpeechTimerLogicSpeechLogAddedNotification = @"BSSpeechTimerLogicSpeechLogAddedNotification";


@interface BSSpeechTimerLogic () <BSSpeechTimerMementoDelegate>


@property (nonatomic,weak) NSTimer* updateTimer;

@property (nonatomic) BOOL timeNotificationsScheduled;
@property (nonatomic,strong,readonly) CNContactStore* contactStore;


@property (nonatomic,readonly) SystemSoundID markGreenSound;
@property (nonatomic,readonly) SystemSoundID markYellowSound;
@property (nonatomic,readonly) SystemSoundID markRedSound;
@property (nonatomic,readonly) SystemSoundID markBlinkSound;

@property (nonatomic, strong) NSData* archivedMemento;

@end


const float BSSpeechTimerLogicBuzzerDuration = 0.5;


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
    BSSpeechLog* model = memento.speechLog;
    if (!model) {
        return;
    }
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
        
        
        NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
        BOOL alertSoundEnabled = [userDefaults boolForKey:BSSpeechTimerPrefKeyTimeMarkAlert];

        // TODO: test this
        BOOL activatingLight = NO;
        switch (currentProgress) {
            case BSSpeechTimeMarkGreen:
                if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markGreenSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkYellow:
                if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markYellowSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkRed:
                if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markRedSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkBlink:
                if (alertSoundEnabled) {
                    AudioServicesPlayAlertSound(self.markBlinkSound);
                }
                activatingLight = YES;
                break;
            case BSSpeechTimeMarkStop:
                break;
            default: // nothing here
                break;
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
    if (awake) {
        if (!_timerActivityToken) {
            _timerActivityToken = [processInfo beginActivityWithOptions:NSActivityIdleDisplaySleepDisabled|NSActivityUserInitiated reason:@"Speech Timing"];
        }
    } else if(!awake) {
        if (_timerActivityToken) {
            [processInfo endActivity:_timerActivityToken];
            _timerActivityToken = nil;
        }
    }
#if TARGET_OS_IPHONE
    // Apparently having having an activity token may not be sufficient for some iPhone devices
    // When testing on Mark Aranovich's iPhone 4 on iOS 7.0.3, the screen locks even with the activity token set.
    // This is still true on iOS 13 – `NSActivityIdleDisplaySleepDisabled` isn't enough to prevent screen lock.
    [UIApplication sharedApplication].idleTimerDisabled = awake;
#endif // TARGET_OS_IPHONE
}


-(void) scheduleTimerForMode:(BSSpeechTimerLogicUpdateMode) mode;
{
    BSUserInterfaceDefaults* params  = [BSUserInterfaceDefaults defaultInstance];
    BOOL keepAwake;
    NSTimeInterval timerRefreshInterval;
    NSTimeInterval timerRefreshTolerance;

    switch (mode) {
        case BSSpeechTimerLogicUpdateModeForeground:
            keepAwake = YES;
            timerRefreshInterval = [params[@"timerIndicatorRefreshInterval"] doubleValue];
            timerRefreshTolerance = [params[@"timerIndicatorRefreshToleranceInterval"] doubleValue];
            break;
        case BSSpeechTimerLogicUpdateModeBackground:
            keepAwake = NO;
            timerRefreshInterval = [params[@"timerIndicatorBackgroundRefreshInterval"] doubleValue];
            timerRefreshTolerance = [params[@"timerIndicatorBackgroundRefreshToleranceInterval"] doubleValue];
            break;
    }
    [self keepAwake:keepAwake];
    [self.updateTimer invalidate];
    NSTimer* updateTimer = [NSTimer
						scheduledTimerWithTimeInterval:timerRefreshInterval
						target:self
						selector:@selector(updateDisplay:)
						userInfo:nil
						repeats:YES];
    if ([updateTimer respondsToSelector:@selector(setTolerance:)]) {
        [updateTimer setTolerance:timerRefreshTolerance];
    }
    self.updateTimer = updateTimer;
#if BETA_VERSION
    {
        NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults boolForKey:BSSpeechTimerPrefKeyScreenshotMode]) {
            // cancel the timer in screenshot mode
            [updateTimer invalidate];
            [self keepAwake:NO];
            self.updateTimer = nil;
        }
    }
#endif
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
    [self autoCreateSpeechLog];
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


-(void) setupTimerNotifications
{
    NSProcessInfo* processInfo = [NSProcessInfo processInfo];
    BSSpeechLog* model = self.memento.speechLog;
    if (model && model.timerState == BSSpeechTimerStateRunning) {
        NSString* notificationBody;
        if ([model.speechTypeName length] > 0 && [model.oratorName length] > 0) {
            notificationBody = [NSString stringWithFormat:@"%@ — %@", model.speechTypeName, model.oratorName];
        } else {
            notificationBody = [NSString stringWithFormat:@"%@", model.speechTypeName];
        }
#if TARGET_OS_MAC && !TARGET_OS_IPHONE
        NSMutableArray __block* localNotifications = nil;
#endif
        void (^scheduleLocalNotification)(NSDate* fireDate,NSString* alertBody) = ^(NSDate* fireDate,NSString* alertTitle){
            if (@available(iOS 10.0, macOS 10.14, *)) {
                id<NSObject> notificationRequestActivity = [processInfo beginActivityWithOptions:NSActivityBackground reason:[NSString stringWithFormat:@"Scheduling Notification at %@", fireDate]];

                UNUserNotificationCenter* notificationCenter = [UNUserNotificationCenter currentNotificationCenter];
                UNMutableNotificationContent* notificationContent = [UNMutableNotificationContent new];
                notificationContent.title = alertTitle;
                notificationContent.body = notificationBody;
                notificationContent.sound = [UNNotificationSound soundNamed:@"pop.aif"];
                // TODO: initialize targetContentIdentifier to point to the proper window.
                NSString* notificationIdentifier = [NSString stringWithFormat:@"com.basilsalad.speechtimer.notification.time-mark.%d", (int)round([fireDate timeIntervalSinceReferenceDate])];

                NSDate* now = [NSDate date];
                NSTimeInterval fireTime = [fireDate timeIntervalSinceDate:now];
                UNTimeIntervalNotificationTrigger* notificationTrigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:fireTime repeats:NO];
                UNNotificationRequest* notificationRequest = [UNNotificationRequest requestWithIdentifier:notificationIdentifier content:notificationContent trigger:notificationTrigger];
                [notificationCenter addNotificationRequest:notificationRequest withCompletionHandler:^(NSError * _Nullable notificationError) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (notificationError) {
                            DDLogError(@"Could not schedule notification at %@ error: %@", fireDate, notificationError);
                        } else {
                            [self.memento.pendingNotificationRequestIdentifiers addObject:notificationIdentifier];
                        }
                        [processInfo endActivity:notificationRequestActivity];
                    });
                }];
            } else {
#if TARGET_OS_IPHONE
                UILocalNotification* alarm = [UILocalNotification new];
                alarm.soundName = @"pop.aif";
                alarm.applicationIconBadgeNumber = 1;
                alarm.fireDate = fireDate;
                alarm.alertTitle = alertTitle;
                alarm.alertBody = notificationBody;
                alarm.userInfo = @{BSSpeechTimeFlagLocalNotificationKey: @YES};
                [[UIApplication sharedApplication] scheduleLocalNotification:alarm];
#else
                NSUserNotificationCenter* userNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
                NSUserNotification* alarm = [NSUserNotification new];
                alarm.soundName = @"pop.aif";
                alarm.deliveryDate = fireDate;
                alarm.title = alertTitle;
                alarm.subtitle = notificationBody;
                alarm.userInfo = @{BSSpeechTimeFlagLocalNotificationKey: @YES};
                
                if (!localNotifications) {
                    localNotifications = [NSMutableArray arrayWithArray:userNotificationCenter.scheduledNotifications];
                }
                [localNotifications addObject:alarm];
#endif
                self.timeNotificationsScheduled = YES;
            }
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
                NSUserNotificationCenter* userNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
                userNotificationCenter.scheduledNotifications = localNotifications;
            }
#endif
        }
    }
}

-(void) clearTimerNotifications
{
    if (@available(iOS 10.0, macOS 10.14, *)) {
        BSSpeechTimerMemento* memento = self.memento;
        UNUserNotificationCenter* notificationCenter = [UNUserNotificationCenter currentNotificationCenter];
        [notificationCenter removePendingNotificationRequestsWithIdentifiers:[memento.pendingNotificationRequestIdentifiers allObjects]];
        [memento.pendingNotificationRequestIdentifiers removeAllObjects];
    } else {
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
    }
    self.timeNotificationsScheduled = NO;
}



-(void)setOratorName:(NSString *)oratorName unifiedContactIdentifier:(NSString*)contactIdentifier
{
    DDLogDebug(@"orator name: %@ address book ID: %@",oratorName,contactIdentifier);
    [self autoCreateSpeechLog];
    id<BSSpeechLogEntry> speechLog = self.speechLog;
    if (speechLog) {
        DDLogDebug(@"Cannot auto-create speech log");
        return;
    }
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
    [nq enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostWhenIdle];
}


-(BOOL) greenButtonPressed:(id) sender;
{
    BSSpeechTimerMemento* memento = self.memento;
    
    if (memento.speechType == nil) {
        // TODO: select speech type.
        DDLogDebug(@"Selecting speech type");
        return NO;
    }
    [self autoCreateSpeechLog];
    BSSpeechLog* timerModel = memento.speechLog;
    if (!timerModel) {
        return NO;
    }
    switch (self.speechLog.timerState) {
        case BSSpeechTimerStateStopped:
            [self.speechLog startTimer];
            [self scheduleTimerForMode:BSSpeechTimerLogicUpdateModeForeground];
            memento.timerStarted = YES;
            memento.lastTimeMark = BSSpeechTimeMarkNone;
            // TODO: add analytics for OS X as well
#if TARGET_OS_IPHONE
        {
            [Flurry logEvent:BSAnalyticsBeaconSpeechTimingSession withParameters:nil timed:YES];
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
            [self scheduleTimerForMode:BSSpeechTimerLogicUpdateModeForeground];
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
    if (!timerModel) {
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
    if (self.managedObjectContext.persistentStoreCoordinator.persistentStores.count == 0) {
        DDLogDebug(@"No persistent store.");
        return;
    }
    if (self.memento.timerStarted && !self.updateTimer) {
        [self scheduleTimerForMode:BSSpeechTimerLogicUpdateModeForeground];
    }
#if BETA_VERSION
    {
        NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults boolForKey:BSSpeechTimerPrefKeyScreenshotMode]) {
            self.memento.lastTimeMark = BSSpeechTimeMarkStarted;

            BSSpeechLog* speechLog = self.speechLog;
            NSManagedObjectContext* objectContext = speechLog.managedObjectContext;
            NSFetchRequest* fetch = [NSFetchRequest new];
            fetch.entity = [BSSpeechType entityInManagedObjectContext:objectContext];
            fetch.predicate = [NSPredicate predicateWithFormat:@"%K == %@", @"speechTypeName", @"Table Topic"];
            fetch.fetchLimit = 1;
            NSArray* result = [objectContext executeFetchRequest:fetch error:nil];
            BSSpeechType* speechType = [result firstObject];
            [self setSpeechType:speechType];
            [self setOratorName:@"Sarah Connor" unifiedContactIdentifier:nil];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                NSTimeInterval speechLogTime = 64; // one minute four seconds
                speechLog.startTime = [NSDate dateWithTimeIntervalSinceNow:-speechLogTime];
                [self updateDisplay:nil];
            });
        }
    }
#endif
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

-(void) autoCreateSpeechLog
{
    id<BSSpeechLogEntry> speechLog = self.speechLog;
    if (speechLog) {
        return;
    }
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    if (objectContext.persistentStoreCoordinator.persistentStores.count == 0) {
        DDLogDebug(@"No persistent store.");
        return;
    }
    BSSpeechTimerMemento* memento = self.memento;
    speechLog = [BSSpeechLog insertInManagedObjectContext:objectContext];
    memento.speechLog = (BSSpeechLog*) speechLog;
    BSSpeechType* selectedSpeechType = memento.speechType;
    if (selectedSpeechType) {
        [speechLog updateTimeMarkFromSpeechType:selectedSpeechType];
    }
    speechLog.oratorName = memento.lastOratorName;
    speechLog.oratorEmailAddresses = memento.lastOratorEmailAddresses;
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostWhenIdle];
}

-(void) cleanupAddressBook
{
    _contactStore = nil;
}

-(BOOL)timerStarted
{
    return self.memento.timerStarted;
}


-(void) didBecomeActive;
{
    if (self.updateTimer) {
        [self scheduleTimerForMode:BSSpeechTimerLogicUpdateModeForeground];
    }
    [self clearTimerNotifications];
}


-(void) willResignActive;
{
    [self setupTimerNotifications];
    if (self.updateTimer) {
        [self scheduleTimerForMode:BSSpeechTimerLogicUpdateModeBackground];
    }
}


-(void) willEnterForeground;
{
    [self wakeUp];
}


-(void) didEnterBackground;
{
    [self.updateTimer invalidate];
    self.updateTimer = nil;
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

-(id<BSSpeechLogEntry>)speechLog
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    // during state restoration, the object context may not exist yet
    if (objectContext) {
        BSSpeechTimerMemento* memento = self.memento;
        BSSpeechLog* speechLog = memento.speechLog;
        // don't auto-create unless based on user action. Otherwise it may be created when document is not yet ready.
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
        id<BSSpeechLogEntry> model = self.speechLog;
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
    [self autoCreateSpeechLog];
    [self willChangeValueForKey:@"speechType"];
    self.memento.speechType = speechType;
    [self didChangeValueForKey:@"speechType"];
    [self.speechLog updateTimeMarkFromSpeechType:speechType];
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

