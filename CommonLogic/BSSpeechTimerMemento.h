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

@interface BSSpeechTimerMemento : NSObject<NSCoding>

@property (nonatomic) BSSpeechTimeMark lastTimeMark;
@property (nonatomic) BOOL timerStarted;

@property (nonatomic,strong) BSSpeechLog* speechLog;

@property (nonatomic,strong) BSSpeechType* speechType;

/*
@property (nonatomic,strong) NSString* greenButtonText;
@property (nonatomic,strong) NSString* redButtonText;
*/

@property (nonatomic) BSSpeechTimerControlButtonState greenButtonState;
@property (nonatomic) BSSpeechTimerControlButtonState redButtonState;

@property (nonatomic,weak) id<BSSpeechTimerMementoDelegate> delegate;

@end
