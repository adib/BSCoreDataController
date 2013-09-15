//
//  BSTimeIntervalFormatter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 15-09-13.
//
//

#import "TimeUtilities.h"
#import "BSTimeIntervalFormatter.h"

@implementation BSTimeIntervalFormatter

- (NSString *)stringForObjectValue:(id)anObject
{
    NSTimeInterval timeInterval = [anObject doubleValue];
    int hours,mins;
    float secs;
    NSString* separator = [NSLocale timeComponentSeparator];
	BSSplitTimeInterval(timeInterval, &hours, &mins, &secs);
	if (hours == 0) {
		return [NSString stringWithFormat:@"%02d%@%02d", mins,separator, (int) roundf(secs)];
	} else {
		return [NSString stringWithFormat:@"%02d%@%02d%@%02d",hours,separator,mins,separator,(int) roundf(secs)];
	}
}


- (BOOL)getObjectValue:(id *)anObject forString:(NSString *)string errorDescription:(NSString **)error
{
    NSString* timeMarkLabel = string;
    NSString* separator = [NSLocale timeComponentSeparator];
    NSArray* components = [timeMarkLabel componentsSeparatedByString:separator];
    NSUInteger componentsCount = components.count;
    float hours = 0;
    float minutes = 0;
    float seconds;
    switch (componentsCount) {
        case 3:
            hours = [components[0] floatValue];
            minutes = [components[1] floatValue];
            seconds  = [components[2] floatValue];
            break;
        case 2:
            minutes = [components[0] floatValue];
            seconds  = [components[1] floatValue];
            break;
        case 1:
            seconds  = [components[0] floatValue];
            break;
        default:
            if (error) {
                *error = NSLocalizedString(@"Invalid time format", @"Time Interval Formatter");
            }
            return NO;
            break;
    }
    
    if (anObject) {
        *anObject = @((NSTimeInterval) hours * 60 * 60 + minutes * 60 + seconds);
    }
    return YES;
}

@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSTimeIntervalFormatter)

