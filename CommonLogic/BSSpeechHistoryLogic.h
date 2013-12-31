//
//  BSSpeechHistoryLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <Foundation/Foundation.h>

// ---
@class BSSpeechTimerModel;
@class BSSpeechHistoryReport;
// ---



@interface BSSpeechHistoryLogic : NSObject<NSCoding>

// removes cached data from memory 
-(void) clearData;


@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;


#if TARGET_OS_IPHONE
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


extern NSString *const BSSpeechHistoryLogicReloadHistoryNotification;
