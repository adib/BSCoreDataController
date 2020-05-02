//
//  BSSpeechTimerMemento.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>
#import "BSSpeechTimerModel.h"
#import "BSSpeechTimerLogic.h"

@class BSSpeechLog;
@class BSSpeechType;

@protocol BSSpeechTimerMementoDelegate <NSObject>

-(NSManagedObjectContext*) managedObjectContext;

@end
// ---

@interface BSSpeechTimerMemento : NSObject<NSSecureCoding>

@property (nonatomic) BSSpeechTimeMark lastTimeMark;
@property (nonatomic) BOOL timerStarted;

@property (nonatomic,strong) BSSpeechLog* speechLog;

@property (nonatomic,strong) BSSpeechType* speechType;


@property (nonatomic) BSSpeechTimerControlButtonState greenButtonState;
@property (nonatomic) BSSpeechTimerControlButtonState redButtonState;

@property (nonatomic,weak) id<BSSpeechTimerMementoDelegate> delegate;

@property (nonatomic,copy) NSSet<NSString*>* lastOratorEmailAddresses;
@property (nonatomic,copy) NSString* lastOratorName;

@property (nonatomic,strong,readonly) NSMutableSet<NSString*>* pendingNotificationRequestIdentifiers;

@end
