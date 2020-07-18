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
@protocol BSSpeechHistoryReportFactory;
@class BSSpeechHistoryReport;
@protocol BSSpeechHistoryLogicAnalytics;
// ---

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechHistoryLogic : NSObject

-(instancetype) initWithAnalytics:(id<BSSpeechHistoryLogicAnalytics>) analytics;

// removes cached data from memory 
-(void) clearData;


@property (nonatomic,weak) NSManagedObjectContext* managedObjectContext;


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

-(void) generateReportWithFactories:(NSDictionary<id,id<BSSpeechHistoryReportFactory>>*) factories completionHandler:(void(^) (NSDictionary<id,BSSpeechHistoryReport*>* reports, NSError* errorOrNil)) completionHandler;

#if TARGET_OS_IPHONE
@property (nonatomic,weak,readwrite) id<UIStateRestoring> restorationParent;
#endif // TARGET_OS_IPHONE

@property (nonatomic, readonly) id<BSSpeechHistoryLogicAnalytics> analytics;

@end


@protocol BSSpeechHistoryLogicAnalytics

-(void) recordClearSpeechHistory;
-(void) recordGenerateReport;
@end

extern NSString *const BSSpeechHistoryLogicReloadHistoryNotification;

NS_ASSUME_NONNULL_END
