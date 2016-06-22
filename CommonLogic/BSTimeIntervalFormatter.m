//
//  BSTimeIntervalFormatter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 15-09-13.
//
//

#import "TimeUtilities.h"
#import "BSTimeIntervalFormatter.h"

@interface BSTimeIntervalFormatter ()

@property (nonatomic,strong,readonly) NSDateComponentsFormatter* minutesFormatter;

@property (nonatomic,strong,readonly) NSDateComponentsFormatter* hoursFormatter;

@end

@implementation BSTimeIntervalFormatter

- (NSString *)stringForObjectValue:(id)anObject
{
    NSTimeInterval timeInterval = [anObject doubleValue];
    return [self stringFromTimeInterval:timeInterval];
}

- (NSString *)stringFromTimeInterval:(NSTimeInterval)timeInterval {
    if (timeInterval < 60 * 60) {
        // less than one hour
        return [self.minutesFormatter stringFromTimeInterval:timeInterval];
    } else {
        return [self.hoursFormatter stringFromTimeInterval:timeInterval];
    }
}



- (BOOL)getObjectValue:(id *)anObject forString:(NSString *)string errorDescription:(NSString **)error
{
    // TODO: update the reverse transform in OS X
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

#pragma mark Property Access

@synthesize hoursFormatter = _hoursFormatter;

-(NSDateComponentsFormatter *)hoursFormatter {
    if (!_hoursFormatter) {
        NSDateComponentsFormatter* f = [NSDateComponentsFormatter new];
        f.allowedUnits = NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond;
        f.allowsFractionalUnits = NO;
        f.unitsStyle = NSDateComponentsFormatterUnitsStylePositional;
        f.zeroFormattingBehavior = NSDateComponentsFormatterZeroFormattingBehaviorPad;
        f.includesApproximationPhrase = NO;
        f.includesTimeRemainingPhrase = NO;
        _hoursFormatter = f;
    }
    return _hoursFormatter;
}

@synthesize minutesFormatter = _minutesFormatter;

-(NSDateComponentsFormatter *)minutesFormatter {
    if (!_minutesFormatter) {
        NSDateComponentsFormatter* f = [NSDateComponentsFormatter new];
        f.allowedUnits = NSCalendarUnitMinute | NSCalendarUnitSecond;
        f.allowsFractionalUnits = NO;
        f.unitsStyle = NSDateComponentsFormatterUnitsStylePositional;
        f.zeroFormattingBehavior = NSDateComponentsFormatterZeroFormattingBehaviorPad;
        f.includesApproximationPhrase = NO;
        f.includesTimeRemainingPhrase = NO;
        _minutesFormatter = f;
    }
    return _minutesFormatter;
}

@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSTimeIntervalFormatter)

