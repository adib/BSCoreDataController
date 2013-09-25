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
    const CGFloat fontSize = 13;
	switch (mark) {
        case BSSpeechTimeMarkNone:
        case BSSpeechTimeMarkStarted:
            // none
            break;
		case BSSpeechTimeMarkRed:
            //attributes[NSFontAttributeName] = [NSFont boldSystemFontOfSize:fontSize];
			attributes[NSForegroundColorAttributeName] =  params[@"timerIndicatorRedTextColor"];
			attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorRedBackgroundColor"];
			break;
		case BSSpeechTimeMarkGreen:
            //attributes[NSFontAttributeName] = [NSFont boldSystemFontOfSize:fontSize];
			attributes[NSForegroundColorAttributeName] =  params[@"timerIndicatorGreenTextColor"];
            attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorGreenBackgroundColor"];
			break;
		case BSSpeechTimeMarkYellow:
            //attributes[NSFontAttributeName] = [NSFont boldSystemFontOfSize:fontSize];
			attributes[NSForegroundColorAttributeName] =  params[@"timerIndicatorYellowTextColor"];
            attributes[NSBackgroundColorAttributeName] =  params[@"timerIndicatorYellowBackgroundColor"];
			break;
        case BSSpeechTimeMarkBlink:
        case BSSpeechTimeMarkStop:
            // invert
            //attributes[NSFontAttributeName] = [NSFont boldSystemFontOfSize:fontSize];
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
