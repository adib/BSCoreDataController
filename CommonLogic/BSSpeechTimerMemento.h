//
//  BSSpeechTimerMemento.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//

#import <Foundation/Foundation.h>
#import "BSSpeechTimerModel.h"


@interface BSSpeechTimerMemento : NSObject<NSCoding>

@property (nonatomic,strong) NSURL* timerModelObjectURI;
@property (nonatomic) BSSpeechTimeMark lastTimeMark;
@property (nonatomic) BOOL timerStarted;

@end
