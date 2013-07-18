//
//  BSSpeechHistoryLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <Foundation/Foundation.h>

#import "SynthesizeSingleton.h"
// ---
@class BSSpeechTimerModel;
// ---



@interface BSSpeechHistoryLogic : NSObject

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(void) reloadData;

//-(void) clearHistory;

-(void) addSpeechTimer:(BSSpeechTimerModel*) model;

-(NSUInteger) countOfHistoryLabels;

-(NSDate*) objectInHistoryLabelsAtIndex:(NSUInteger) index;

-(NSUInteger) countOfSpeechTimersAtHistoryIndex:(NSUInteger) historyLabelIndex;

-(BSSpeechTimerModel*) speechTimerAtHindex:(NSUInteger) timerIndex atHistoryIndex:(NSUInteger) historyLabelIndex;

-(NSString*) formattedHistoryLabelAtIndex:(NSUInteger) historyIndex;


@end

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechHistoryLogic)

extern NSString *const BSSpeechHistoryLogicTimerAddedNotification;
