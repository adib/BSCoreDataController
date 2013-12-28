//
//  BSSpeechConfigLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 04-08-13.
//
//

#import <Foundation/Foundation.h>

#import "SynthesizeSingleton.h"
// ---
@class BSSpeechTimerModel;
// ---
@interface BSSpeechConfigLogic : NSObject<NSCoding>

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(void) setupSpeechTypes;
-(void) cleanupSpeechTypes;



@end


extern NSString* const BSSpeechConfigLogicReloadSpeechTypesNotification;
extern NSString* const BSSpeechConfigLogicInsertedSpeechTypesKey;
extern NSString* const BSSpeechConfigLogicUpdatedSpeechTypesKey;
extern NSString* const BSSpeechConfigLogicDeletedSpeechTypesKey;