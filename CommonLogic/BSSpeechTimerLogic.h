//
//  BSSpeechTimerLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>
#import <AddressBook/AddressBook.h>
#import "SynthesizeSingleton.h"
#import "BSSpeechTimerModel.h"

// ---
@class BSSpeechTimerLogic;
@class BSSpeechTimerMemento;
@class BSSpeechType;
@class BSSpeechLog;
// ---

// ---

@interface BSSpeechTimerLogic : NSObject

//@property (nonatomic,weak) id<BSSpeechTimerLogicDelegate> delegate;
//@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(BOOL) greenButtonPressed:(id) sender;
-(BOOL) redButtonPressed:(id) sender;

-(void) refreshDisplays;


- (void)encodeRestorableStateWithCoder:(NSCoder *)coder;
- (void)decodeRestorableStateWithCoder:(NSCoder *)coder;

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic,strong) BSSpeechType* speechType;

@property (nonatomic,readonly) NSString* redButtonText;
@property (nonatomic,readonly) NSString* greenButtonText;
@property (nonatomic,readonly) NSString* oratorName;
@property (nonatomic,strong,readonly) BSSpeechLog* speechLog;

@property (nonatomic,readonly) BOOL showTimeSeparator;
@property (nonatomic,readonly) NSTimeInterval displayedTime;
@property (nonatomic,readonly) float currentProgress;


-(void) setOratorName:(NSString *)oratorName addressBookRecordID:(ABRecordID) recordID;
@end


extern NSString* const BSSpeechTimerLogicUpdateTimerDisplayNotification;
extern NSString* const BSSpeechTimerLogicUpdateButtonTextsNotification;
extern NSString* const BSSpeechTimerLogicUpdateTimeMarkNotification;
extern NSString* const BSSpeechTimerLogicUpdateTimerLightsTextNotification;

/*
extern NSString* const BSSpeechTimerLogicRedButtonTextKey;
extern NSString* const BSSpeechTimerLogicGreenButtonTextKey;
*/
extern NSString* const BSSpeechTimerLogicCurrentTimeMarkKey;
extern NSString* const BSSpeechTimerLogicPreviousTimeMarkKey;


extern NSString* const BSSpeechTimerLogicOratorNameTextKey;
//extern NSString* const BSSpeechTimerLogicSpeechTypeTextKey;

//extern NSString* const BSSpeechTimerLogicDisplayTimeKey;
//extern NSString* const BSSpeechTimerLogicShowTimeSeparatorKey;
//extern NSString* const BSSpeechTimerLogicProgressValueKey;


DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerLogic)