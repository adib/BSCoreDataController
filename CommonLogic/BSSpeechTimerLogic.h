//
//  BSSpeechTimerLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>
#import <AddressBook/AddressBook.h>

#if TARGET_OS_MAC && !TARGET_OS_IPHONE
#import <AddressBook/ABAddressBookC.h>
#endif // TARGET_OS_MAC && !TARGET_OS_IPHONE

#import "BSSpeechTimerModel.h"

// ---
@class BSSpeechTimerLogic;
@class BSSpeechTimerMemento;
@class BSSpeechType;
@class BSSpeechLog;
// ---

typedef enum {
    BSSpeechTimerControlButtonStateNone,
    BSSpeechTimerControlButtonStateStart,
    BSSpeechTimerControlButtonStatePause,
    BSSpeechTimerControlButtonStateResume,
    BSSpeechTimerControlButtonStateStop,
    BSSpeechTimerControlButtonStateReset
} BSSpeechTimerControlButtonState;

// ---

@interface BSSpeechTimerLogic : NSObject<NSCoding>

//@property (nonatomic,weak) id<BSSpeechTimerLogicDelegate> delegate;
//@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(BOOL) greenButtonPressed:(id) sender;
-(BOOL) redButtonPressed:(id) sender;

-(BOOL) timerStarted;

-(void) refreshDisplays;


@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic,strong) BSSpeechType* speechType;
@property (nonatomic,readonly) BSSpeechTimerControlButtonState greenButtonState;
@property (nonatomic,readonly) BSSpeechTimerControlButtonState redButtonState;

@property (nonatomic,readonly) NSString* oratorName;
@property (nonatomic,strong,readonly) BSSpeechLog* speechLog;

@property (nonatomic,readonly) BOOL showTimeSeparator;
@property (nonatomic,readonly) NSTimeInterval displayedTime;
@property (nonatomic,readonly) float currentProgress;


-(void) setOratorName:(NSString *)oratorName addressBookRecordID:(id) recordID;

#if TARGET_OS_IPHONE
@property (nonatomic,weak,readwrite) id<UIStateRestoring> restorationParent;
#else
@property (nonatomic,weak,readwrite) NSWindow* speechTimerControlWindow;
#endif // TARGET_OS_IPHONE


-(void) wakeUp;

@end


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


