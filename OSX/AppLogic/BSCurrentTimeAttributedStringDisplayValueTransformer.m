//
//  BSCurrentTimeAttributedStringDisplayValueTransformer.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-09-13.
//
//
#import "BSUserInterfaceDefaults.h"
#import "BSTimeIntervalFormatter.h"
#import "BSSpeechTimerModel.h"
#import "BSCurrentTimeAttributedStringDisplayValueTransformer.h"

@implementation BSCurrentTimeAttributedStringDisplayValueTransformer

+(void) registerValueTransformer
{
    [self setValueTransformer:[self new] forName:NSStringFromClass(self)];
}


+ (Class)transformedValueClass
{
    return [NSAttributedString class];
}

+ (BOOL)allowsReverseTransformation
{
    return NO;
}

- (id)transformedValue:(id)value {
    
    if (![value isKindOfClass:[BSSpeechTimerModel class]]) {
        return nil;
    }
    BSSpeechTimerModel* timerModel = value;
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    BSSpeechTimeMark mark = [timerModel currentTimeMark];
    NSMutableDictionary* attributes = [NSMutableDictionary new];
	switch (mark) {
        case BSSpeechTimeMarkNone:
        case BSSpeechTimeMarkStarted:
            // none
            break;
		case BSSpeechTimeMarkRed:
            attributes[NSForegroundColorAttributeName] =  params[@"timerIndicatorRedTextColor"];
            if (@available(macOS 10.14, *)) {
                attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorDarkRedBackgroundColor"];
            } else {
                attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorRedBackgroundColor"];
            }
			break;
		case BSSpeechTimeMarkGreen:
            attributes[NSForegroundColorAttributeName] =  params[@"timerIndicatorGreenTextColor"];
            if (@available(macOS 10.14, *)) {
                attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorDarkGreenBackgroundColor"];
            } else {
                attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorGreenBackgroundColor"];
            }
			break;
		case BSSpeechTimeMarkYellow:
            attributes[NSForegroundColorAttributeName] =  params[@"timerIndicatorYellowTextColor"];
            if (@available(macOS 10.14, *)) {
                attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorDarkYellowBackgroundColor"];
            } else {
                attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorYellowBackgroundColor"];
            }
			break;
        case BSSpeechTimeMarkBlink:
        case BSSpeechTimeMarkStop:
            // invert
			attributes[NSForegroundColorAttributeName] =  [NSColor textBackgroundColor];
            attributes[NSBackgroundColorAttributeName] =  [NSColor textColor];
            break;
        default:
            break;
	}

    NSString* formatted = [[BSTimeIntervalFormatter defaultInstance] stringForObjectValue:@([timerModel currentTime])];
    return [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %@ ",formatted] attributes:attributes];
}
@end
