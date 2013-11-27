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


#if TARGET_OS_IPHONE
-(void) reloadData;
-(void) addSpeechTimer:(BSSpeechTimerModel*) model;
-(NSUInteger) countOfHistoryLabels;
#endif

-(void) deleteAllHistoryItems;

#if TARGET_OS_IPHONE
-(NSDate*) objectInHistoryLabelsAtIndex:(NSUInteger) index;

-(NSUInteger) countOfSpeechTimersAtHistoryIndex:(NSUInteger) historyLabelIndex;

-(BSSpeechTimerModel*) speechTimerAtHindex:(NSUInteger) timerIndex atHistoryIndex:(NSUInteger) historyLabelIndex;

-(NSString*) formattedHistoryLabelAtIndex:(NSUInteger) historyIndex;
#endif

-(void) generateReportWithCompletionHandler:(void(^)(BSSpeechHistoryReport* report,NSError* errorOrNil)) completionHandler;

#if TARGET_OS_IPHONE
@property (nonatomic,weak,readwrite) id<UIStateRestoring> restorationParent;
#endif // TARGET_OS_IPHONE

@end

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechHistoryLogic)

extern NSString *const BSSpeechHistoryLogicReloadHistoryNotification;
