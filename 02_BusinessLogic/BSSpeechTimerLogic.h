//
//  BSSpeechTimerLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimerModel.h"
#import "BSSpeechLogEntry.h"
#import "BSSpeechTimeEntity.h"


// ---
@class BSSpeechTimerLogic;
@class BSSpeechTimer;
@class BSSpeechType;
@class BSSpeechLog;
@class BSSpeechTimerMemento;
@protocol BSSpeechTimerLogicAnalytics;
// ---

NS_ASSUME_NONNULL_BEGIN

// ---

/**
 Provide BSSpeechTimerLogic a way to lookup contact information.
 */

@protocol BSSpeechTimerLogicContactAccessor<NSObject>

-(NSSet<NSString *>* _Nullable) lookupEmailFromUnifiedContactIdentifier:(NSString* _Nullable) contactIdentifier;

@end

/**
 Provide BSSpeechTimerLogic to send alerts or other system sounds
 */
@protocol BSSpeechTimerLogicAlerter <NSObject>

-(void) playMarkGreenSound;

-(void) playMarkYellowSound;

-(void) playMarkRedSound;

-(void) playMarkBlinkSound;

@end

// ---

/**
 Provide BSSpeechTimerLogic a way to present notifications.
 */
@protocol BSSpeechTimerLogicNotificationEmitter <NSObject>

/**
 Post a user notification request and return its identifier when successful.
 */
-(void) presentNotificationAt:(NSDate*) fireDate
                        title:(NSString*) notificationTitle
                         body:(NSString*) notificationBody
      targetContentIdentifier:(NSString* _Nullable) contentIdentifier
notificationIdentifierReceiver:(void( ^)(NSString* _Nullable)) receiver;


-(BOOL) removePendingNotificationWithIdentifiers:(NSSet<NSString*>*) notificationIdentifiers;

@end

// ---
@interface BSSpeechTimerLogic : NSObject

-(instancetype) initWithAnalytics:(id<BSSpeechTimerLogicAnalytics>) analytics;

-(BOOL) greenButtonPressed:(id) sender;
-(BOOL) redButtonPressed:(id) sender;

-(BOOL) timerStarted;

@property (nonatomic,weak) NSManagedObjectContext* managedObjectContext;


@property (nonatomic,strong, nullable) id<BSSpeechTypeEntity> speechType;
@property (nonatomic,readonly) BSSpeechTimerControlButtonState greenButtonState;
@property (nonatomic,readonly) BSSpeechTimerControlButtonState redButtonState;

@property (nonatomic,strong,readonly, nullable) id<BSSpeechLogEntry> speechLog;

@property (nonatomic,strong,nullable) id<BSSpeechTimerLogicAlerter> alerter;
@property (nonatomic,strong,nullable) id<BSSpeechTimerLogicContactAccessor> contactAccessor;

@property (nonatomic, strong, nullable) id<BSSpeechTimerLogicNotificationEmitter> notificationEmitter;

@property (nonatomic,readonly) BOOL showTimeSeparator;
@property (nonatomic,readonly) NSTimeInterval displayedTime;
@property (nonatomic,readonly) float currentProgress;

@property (nonatomic, strong) NSUserDefaults* userDefaults;

-(NSURL* _Nullable) currentSpeechLogIdentifier;

-(void)setOratorName:(NSString* _Nullable)oratorName unifiedContactIdentifier:(NSString* _Nullable)contactIdentifier;

#if TARGET_OS_IPHONE

#else
@property (nonatomic,weak,readwrite) NSWindow* speechTimerControlWindow;
#endif // TARGET_OS_IPHONE

@property (nonatomic,strong, nullable) BSSpeechTimerMemento* memento;

-(void) didBecomeActive;
-(void) willResignActive;

-(void) didEnterBackground;
-(void) willEnterForeground;



-(void) wakeUp;

@end


@protocol BSSpeechTimerLogicAnalytics

-(void) recordStartTiming;

-(void) recordStopTiming;

@end


#if !TARGET_OS_IPHONE
@interface NSObject (SpeechTimerLogic)

-(void) flagButtonPressed:(id) sender;
-(void) greenButtonPressed:(id) sender;
-(void) redButtonPressed:(id) sender;

@end
#endif

// ---

// state restoration
#if TARGET_OS_IPHONE

@interface BSSpeechTimerLogic (StateRestoration)


@end

#endif // TARGET_OS_IPHONE



extern NSString* const BSSpeechTimerLogicUpdateTimerDisplayNotification;
extern NSString* const BSSpeechTimerLogicUpdateButtonTextsNotification;
extern NSString* const BSSpeechTimerLogicUpdateTimeMarkNotification;
extern NSString* const BSSpeechTimerLogicUpdateTimerLightsTextNotification;

extern NSString* const BSSpeechTimerLogicSpeechLogAddedNotification;

extern NSString* const BSSpeechTimerShowFlagNotification;

extern NSString* const BSSpeechTimerLogicCurrentTimeMarkKey;
extern NSString* const BSSpeechTimerLogicPreviousTimeMarkKey;

extern NSString* const BSSpeechTimerLogicOratorNameTextKey;
//extern NSString* const BSSpeechTimerLogicSpeechTypeTextKey;

//extern NSString* const BSSpeechTimerLogicDisplayTimeKey;
//extern NSString* const BSSpeechTimerLogicShowTimeSeparatorKey;
//extern NSString* const BSSpeechTimerLogicProgressValueKey;


#if !TARGET_OS_IPHONE
void BSTimerControlButtonUpdateState(NSButton* button,BSSpeechTimerControlButtonState state);
#endif

NS_ASSUME_NONNULL_END

