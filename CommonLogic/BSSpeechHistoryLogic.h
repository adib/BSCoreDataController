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
@class BSSpeechHistoryReport;
// ---



@interface BSSpeechHistoryLogic : NSObject
#if TARGET_OS_IPHONE
<UIStateRestoring>
#endif


@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(void) reloadData;


-(void) addSpeechTimer:(BSSpeechTimerModel*) model;

-(NSUInteger) countOfHistoryLabels;
-(void) deleteAllHistoryItems;

-(NSDate*) objectInHistoryLabelsAtIndex:(NSUInteger) index;

-(NSUInteger) countOfSpeechTimersAtHistoryIndex:(NSUInteger) historyLabelIndex;

-(BSSpeechTimerModel*) speechTimerAtHindex:(NSUInteger) timerIndex atHistoryIndex:(NSUInteger) historyLabelIndex;

-(NSString*) formattedHistoryLabelAtIndex:(NSUInteger) historyIndex;

-(void) generateReportWithCompletionHandler:(void(^)(BSSpeechHistoryReport* report,NSError* errorOrNil)) completionHandler;

#if TARGET_OS_IPHONE
@property (nonatomic,weak,readwrite) id<UIStateRestoring> restorationParent;
#endif // TARGET_OS_IPHONE

@end

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechHistoryLogic)

extern NSString *const BSSpeechHistoryLogicTimerAddedNotification;
