//
//  BSSpeechConfigLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 04-08-13.
//
//

#import <Foundation/Foundation.h>


// ---
@class BSSpeechTimerModel;
@protocol BSSpeechConfigLogicAnalytics;
// ---

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechConfigLogic : NSObject

-(instancetype) initWithAnalytics:(id<BSSpeechConfigLogicAnalytics>) analytics;

@property (nonatomic,weak) NSManagedObjectContext* managedObjectContext;

-(void) setupSpeechTypes;
-(void) cleanupSpeechTypes;

@property (nonatomic, readonly) id<BSSpeechConfigLogicAnalytics> analytics;


@end

@protocol BSSpeechConfigLogicAnalytics

-(void) recordSpeechTypeToggleEditMode:(BOOL) editing featureValid:(BOOL) featureValid;
-(void) recordSpeechTypeEditCompletedWithFeatureValid:(BOOL) featureValid;
-(void) recordSpeechTypeDeleteCompletedWithFeatureValid:(BOOL) featureValid;
-(void) recordSpeechTypeCreateWithFeatureValid:(BOOL) featureValid;

@end

extern NSString* const BSSpeechConfigLogicReloadSpeechTypesNotification;
extern NSString* const BSSpeechConfigLogicInsertedSpeechTypesKey;
extern NSString* const BSSpeechConfigLogicUpdatedSpeechTypesKey;
extern NSString* const BSSpeechConfigLogicDeletedSpeechTypesKey;

NS_ASSUME_NONNULL_END

