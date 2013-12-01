//
//  BSSpeechTimerWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-09-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import "FoundationAdditions.h"
#import "BSTimeIntervalView.h"

#import "BSSpeechType.h"

#import "BSDisplayTextField.h"
#import "BSSpeechTimerWindowControllerOSX.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"
#import "BSSpeechTimerLogic.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerModel.h"
#import "SpeechTimerConstants.h"


@implementation BSSpeechTimerWindowControllerOSX

+(NSDictionary*) labelBindingOptions
{
    static NSDictionary* dict;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = @{NSAllowsNullArgumentBindingOption: @YES};
    });
    return dict;
}


-(NSManagedObjectContext*) managedObjectContext
{
    return self.speechTimerLogic.managedObjectContext;
}

#pragma mark Factories

-(BSTimeIntervalView*) newTimerIndicatorLabel
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    BSTimeIntervalView* label = [[BSTimeIntervalView alloc] initWithFrame:NSZeroRect];
    
    label.wantsLayer = YES;
    label.separatorDisplayed = YES;
    
    CALayer* layer = label.layer;
    layer.cornerRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
    return label;
}


-(NSTextField*) newDisplayLabel
{
    BSDisplayTextField* label = [[BSDisplayTextField alloc] initWithFrame:NSZeroRect];
    label.adjustsFontSizeToFitWidth = YES;
    label.bezeled = NO;
    label.drawsBackground = NO;
    label.editable = NO;
    label.selectable = NO;
    [label.cell setUsesSingleLineMode:YES];
    return label;
}


-(void) blinkFromTimer:(NSTimer*) timer
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
        context.allowsImplicitAnimation = YES;
        context.duration = [params[@"timeIndicatorBlinkInterval"] doubleValue] / 2;
        if (self.blinkActive) {
            self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorGreenBackgroundColor"] CGColor];
            self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorYellowBackgroundColor"] CGColor];
            self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorRedBackgroundColor"] CGColor];
        } else {
            // make it dark
            self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
            self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
            self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
        }
    } completionHandler:^{
        self.blinkActive = !self.blinkActive;
    }];
}

#pragma mark Notification Handlers

-(void) updateTimerLightsText:(NSNotification*) notification
{
    /*
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    BSSpeechType* speechType = timerLogic.speechType;
    self.timerIndicatorGreenLabel.displayedTime = speechType.timeMarkGreenValue;
    self.timerIndicatorYellowLabel.displayedTime = speechType.timeMarkYellowValue;
    self.timerIndicatorRedLabel.displayedTime = speechType.timeMarkRedValue;
     */
    /*
    if (_timerProgressStopLabel) {
        _timerProgressStopLabel.text = BSNotNilString(timerLogic.speechType.timeMarkBlinkLabel);
    }*/
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = notification.object;
    BSTimeIntervalView* timeIntervalView = _currentTimeView;
    timeIntervalView.separatorDisplayed = timerLogic.showTimeSeparator;
    timeIntervalView.displayedTime = timerLogic.displayedTime;
    
    /*
    if (_timerProgressView) {
        float currentProgress = timerLogic.currentProgress;
        // don't animate because we're already changing it rapidly
        [_timerProgressView setProgress:currentProgress animated:NO];
    }
     */
    
}


-(void) updateTimeMark:(NSNotification*) notification
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* userInfo = notification.userInfo;
    BSSpeechTimeMark lastTimeMark = [userInfo[BSSpeechTimerLogicPreviousTimeMarkKey] intValue];
    BSSpeechTimeMark currentTimeMark = [userInfo[BSSpeechTimerLogicCurrentTimeMarkKey] intValue];
    
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
        context.allowsImplicitAnimation = YES;
        context.duration = [params[@"timeIndicatorColorChangeAnimationInterval"] doubleValue];

        switch (lastTimeMark) {
            case BSSpeechTimeMarkGreen:
                self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkYellow:
                self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkRed:
                self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkBlink:
                
                [self.blinkTimer invalidate];
                self.blinkTimer = nil;
                break;
            default:
                break;
        }

        switch (currentTimeMark) {
            case BSSpeechTimeMarkGreen:
                self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorGreenBackgroundColor"] CGColor];
                
                break;
            case BSSpeechTimeMarkYellow:
                self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorYellowBackgroundColor"] CGColor];
                break;
                
            case BSSpeechTimeMarkRed:
                self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorRedBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkBlink: {
                NSTimer* blinkTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"timeIndicatorBlinkInterval"] doubleValue]/2 target:self selector:@selector(blinkFromTimer:) userInfo:nil repeats:YES];
                
                if ([blinkTimer respondsToSelector:@selector(setTolerance:)]) {
                    [blinkTimer setTolerance:[params[@"timerIndicatorRefreshInterval"] doubleValue]];
                }
                [self.blinkTimer invalidate];
                self.blinkTimer = blinkTimer;
            
            }   break;
            case BSSpeechTimeMarkNone:
            case BSSpeechTimeMarkStarted:
                // reset
                self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
                self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
                self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
                break;
            default:
                break;
        }

    } completionHandler:nil];
}


-(void) updateButtonTexts:(NSNotification*) notification
{
    // no-op
}

-(void) documentAvailable:(NSNotification*) notification
{
    
}


#pragma mark NSObject

-(void)dealloc
{
    [self.blinkTimer invalidate];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
        
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self
               selector:@selector(documentAvailable:) name:BSSpeechTimerDocumentAvailableNotification object:nil];
        
    }
    return self;
}

#pragma mark Property Access

@synthesize timerIndicatorGreenLabel = _timerIndicatorGreenLabel;

-(BSTimeIntervalView *)timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];
        _timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
        [_timerIndicatorGreenLabel bind:@"displayedTime" toObject:self withKeyPath:@"speechTimerLogic.speechType.timeMarkGreen" options:[[self class]labelBindingOptions]];
        
        CALayer* layer = _timerIndicatorGreenLabel.layer;
        layer.backgroundColor = [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
        layer.borderColor = [params[@"timerIndicatorGreenBackgroundColor"] CGColor];
        layer.borderWidth = [params[@"timerIndicatorBorderWidth"] floatValue];
    }
    return _timerIndicatorGreenLabel;
}

@synthesize timerIndicatorYellowLabel = _timerIndicatorYellowLabel;

-(BSTimeIntervalView *)timerIndicatorYellowLabel
{
    if (!_timerIndicatorYellowLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerIndicatorYellowLabel = [self newTimerIndicatorLabel];
        _timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
        [_timerIndicatorYellowLabel bind:@"displayedTime" toObject:self withKeyPath:@"speechTimerLogic.speechType.timeMarkYellow" options:[[self class]labelBindingOptions]];

        CALayer* layer = _timerIndicatorYellowLabel.layer;
        layer.backgroundColor = [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
        layer.borderColor = [params[@"timerIndicatorYellowBackgroundColor"] CGColor];
        layer.borderWidth = [params[@"timerIndicatorBorderWidth"] floatValue];
    }
    return _timerIndicatorYellowLabel;
}

@synthesize timerIndicatorRedLabel = _timerIndicatorRedLabel;

-(BSTimeIntervalView *)timerIndicatorRedLabel
{
    if (!_timerIndicatorRedLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerIndicatorRedLabel = [self newTimerIndicatorLabel];
        _timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
        [_timerIndicatorRedLabel bind:@"displayedTime" toObject:self withKeyPath:@"speechTimerLogic.speechType.timeMarkRed" options:[[self class]labelBindingOptions]];

        CALayer* layer = _timerIndicatorRedLabel.layer;
        layer.backgroundColor = [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
        layer.borderColor = [params[@"timerIndicatorRedBackgroundColor"] CGColor];
        layer.borderWidth = [params[@"timerIndicatorBorderWidth"] floatValue];

    }
    return _timerIndicatorRedLabel;
}

@synthesize currentTimeView = _currentTimeView;

-(BSTimeIntervalView *)currentTimeView
{
    if (!_currentTimeView) {
        _currentTimeView = [[BSTimeIntervalView alloc] initWithFrame:NSZeroRect];
    }
    return _currentTimeView;
}

-(void)setSpeechTimerLogic:(BSSpeechTimerLogic *)speechTimerLogic
{
    
    if (speechTimerLogic != _speechTimerLogic) {
        
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        if (_speechTimerLogic) {
            /*
            [self.timerIndicatorGreenLabel unbind:@"displayedTime"];
            [self.timerIndicatorYellowLabel unbind:@"displayedTime"];
            [self.timerIndicatorRedLabel unbind:@"displayedTime"];
            */
            [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:_speechTimerLogic];
            [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:_speechTimerLogic];
            [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:_speechTimerLogic];
            [nc removeObserver:self name:BSSpeechTimerLogicUpdateButtonTextsNotification object:_speechTimerLogic];
        }
        
        [self willChangeValueForKey:@"speechTimerLogic"];
        _speechTimerLogic = speechTimerLogic;
        [self didChangeValueForKey:@"speechTimerLogic"];

        if (speechTimerLogic) {
            /*
            static NSDictionary* labelBindingOptions;
            static dispatch_once_t onceToken;
            dispatch_once(&onceToken, ^{
                labelBindingOptions = @{NSAllowsNullArgumentBindingOption: @YES};
            });

            [self.timerIndicatorGreenLabel bind:@"displayedTime" toObject:speechTimerLogic withKeyPath:@"speechType.timeMarkGreen" options:labelBindingOptions];
            [self.timerIndicatorYellowLabel bind:@"displayedTime" toObject:speechTimerLogic withKeyPath:@"speechType.timeMarkYellow" options:labelBindingOptions];
            [self.timerIndicatorRedLabel bind:@"displayedTime" toObject:speechTimerLogic withKeyPath:@"speechType.timeMarkRed" options:labelBindingOptions];
             */

            [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:speechTimerLogic];
            [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:speechTimerLogic];
            [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:speechTimerLogic];
            [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:speechTimerLogic];
        }
    }
}
@end
