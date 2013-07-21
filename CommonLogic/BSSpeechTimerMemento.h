//
//  BSSpeechTimerMemento.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>
#import "BSSpeechTimerModel.h"

@class BSSpeechLog;
@class BSSpeechType;

@interface BSSpeechTimerMemento : NSObject<NSCoding>

@property (nonatomic) BSSpeechTimeMark lastTimeMark;
@property (nonatomic) BOOL timerStarted;

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic,strong) BSSpeechLog* speechLog;

@property (nonatomic,strong) BSSpeechType* speechType;

@end
