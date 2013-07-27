//
//  BSSpeechTimerLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>
#import "SynthesizeSingleton.h"
#import "BSSpeechTimerModel.h"

// ---
@class BSSpeechTimerLogic;
@class BSSpeechTimerMemento;
@class BSSpeechType;
// ---

/*
@protocol BSSpeechTimerLogicDelegate <NSObject>

-(void) speechTimerLogic:(BSSpeechTimerLogic*) logic updateTimerDisplayText:(NSString*) timerDisplayText;

-(void) speechTimerLogic:(BSSpeechTimerLogic*) logic setGreenButtonText:(NSString*) greenButtonText setRedButtonText:(NSString*) redButtonText;

-(void) speechTimerLogic:(BSSpeechTimerLogic*) logic updateTimeMark:(BSSpeechTimeMark) currentTimeMark fromTimeMark:(BSSpeechTimeMark) oldTimeMark;
@end
 */

// ---

@interface BSSpeechTimerLogic : NSObject

//@property (nonatomic,weak) id<BSSpeechTimerLogicDelegate> delegate;
//@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(void) greenButtonPressed:(id) sender;
-(void) redButtonPressed:(id) sender;

-(void) refreshDisplays;

-(void) selectSpeechType:(BSSpeechType*) speechType;
-(BSSpeechType*) selectedSpeechType;

@property (nonatomic,strong) BSSpeechTimerMemento* memento;
@property (nonatomic,readonly) NSManagedObjectContext* managedObjectContext;

@end


extern NSString* const BSSpeechTimerLogicUpdateTimerDisplayNotification;
extern NSString* const BSSpeechTimerLogicUpdateButtonTextsNotification;
extern NSString* const BSSpeechTimerLogicUpdateTimeMarkNotification;
extern NSString* const BSSpeechTimerLogicUpdateTimerLightsTextNotification;
//extern NSString* const BSSpeechTimerLogicUpdateSpeechTypeTextNotification;

extern NSString* const BSSpeechTimerLogicRedButtonTextKey;
extern NSString* const BSSpeechTimerLogicGreenButtonTextKey;

extern NSString* const BSSpeechTimerLogicCurrentTimeMarkKey;
extern NSString* const BSSpeechTimerLogicPreviousTimeMarkKey;

extern NSString* const BSSpeechTimerLogicGreenLightTextKey;
extern NSString* const BSSpeechTimerLogicYellowLightTextKey;
extern NSString* const BSSpeechTimerLogicRedLightTextKey;

extern NSString* const BSSpeechTimerLogicOratorNameTextKey;
extern NSString* const BSSpeechTimerLogicSpeechTypeTextKey;

extern NSString* const BSSpeechTimerLogicDisplayTimeKey;
extern NSString* const BSSpeechTimerLogicShowTimeSeparatorKey;
extern NSString* const BSSpeechTimerLogicProgressValueKey;

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerLogic)