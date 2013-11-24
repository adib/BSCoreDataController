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
@interface BSSpeechConfigLogic : NSObject
#if TARGET_OS_IPHONE
<UIStateRestoring>
#endif

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

-(void) setupSpeechTypes;


#if TARGET_OS_IPHONE
@property (nonatomic,weak,readwrite) id<UIStateRestoring> restorationParent;
#endif // TARGET_OS_IPHONE

@end


extern NSString* const BSSpeechConfigLogicReloadSpeechTypesNotification;
extern NSString* const BSSpeechConfigLogicInsertedSpeechTypesKey;
extern NSString* const BSSpeechConfigLogicUpdatedSpeechTypesKey;
extern NSString* const BSSpeechConfigLogicDeletedSpeechTypesKey;