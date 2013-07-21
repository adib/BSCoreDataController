//
//  BSSpeechTimerMemento.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import "BSSpeechTimerMemento.h"

@implementation BSSpeechTimerMemento

- (id)initWithCoder:(NSCoder *)decoder
{
    if (self = [super init]) {
        self.timerModelObjectURI = [decoder decodeObjectForKey:@"timerModelObjectURI"];
		self.timerStarted = [decoder decodeBoolForKey:@"timerStarted"];
		self.lastTimeMark = [decoder decodeIntForKey:@"lastTimeMark"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)encoder
{
	[encoder encodeObject:self.timerModelObjectURI forKey:@"timerModelObjectURI"];
	[encoder encodeBool:self.timerStarted forKey:@"timerStarted"];
	[encoder encodeInt:self.lastTimeMark forKey:@"lastTimeMark"];
}


@end
