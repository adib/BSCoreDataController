//
//  BSSpeechTimerWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-09-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import "BSSpeechTimerDataController.h"
#import "FoundationAdditions.h"
#import "BSTimeIntervalView.h"

#import "BSSpeechLog.h"

#import "BSDisplayTextField.h"
#import "BSTimerControlTouchBarController.h"

#import "BSSpeechTimerWindowControllerOSX.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"
#import "BSSpeechTimerLogic.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerModel.h"
#import "SpeechTimerConstants.h"


@implementation BSSpeechTimerWindowControllerOSX {
    BOOL _didPostWindowInitialization;
}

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

-(void) reloadData
{
    [self updateTimerLightsText:nil];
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

-(BSTimerControlTouchBarController*) newTouchBarController {
    DDLogDebug(@"Subclasses need to override this method.");
    return nil;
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
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    BSSpeechLog* obj = timerLogic.speechLog;
    self.timerIndicatorGreenLabel.displayedTime = obj.timeMarkGreenValue;
    self.timerIndicatorYellowLabel.displayedTime = obj.timeMarkYellowValue;
    self.timerIndicatorRedLabel.displayedTime = obj.timeMarkRedValue;
    [self invalidateRestorableState];
    /*
    if (_timerProgressStopLabel) {
        _timerProgressStopLabel.text = BSNotNilString(timerLogic.speechType.timeMarkBlinkLabel);
    }*/
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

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
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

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
    } completionHandler:^{
        [self invalidateRestorableState];
    }];
}


-(void) updateButtonTexts:(NSNotification*) notification
{
    // no-op
}

-(void) dataAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    //self.speechTimerLogic = ctrl.speechTimerLogic;
    [self reloadData];
}


#pragma mark NSObject

-(void)dealloc
{
    [self.blinkTimer invalidate];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark NSResponder

-(NSTouchBar *)makeTouchBar {
    if (!NSClassFromString(@"NSTouchBar")) {
        return nil;
    }
    return [self.touchBarController makeTouchBar];
}

#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self
               selector:@selector(dataAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:nil];

        window.delegate = self;
        
    }
    return self;
}

#pragma mark NSWindowDelegate

- (BOOL)windowShouldClose:(id)sender
{
    return YES;
}

/*
-(NSWindow*) window
{
    NSWindow* window = [super window];
    if (window && !_didPostWindowInitialization) {
        [self loadData];
        _didPostWindowInitialization = YES;
    }
    return window;
}
 */

#pragma mark Property Access

@synthesize timerIndicatorGreenLabel = _timerIndicatorGreenLabel;

-(BSTimeIntervalView *)timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];
        _timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
        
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
        if(NSAppKitVersionNumber >= NSAppKitVersionNumber10_13_4) {
            _currentTimeView.textColor = [NSColor textColor];
        }
    }
    return _currentTimeView;
}


@synthesize touchBarController = _touchBarController;

-(BSTimerControlTouchBarController *)touchBarController {
    if(!_touchBarController) {
        _touchBarController = [self newTouchBarController];
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        if (timerLogic) {
            _touchBarController.speechTimerLogic = timerLogic;
        }
    }
    return _touchBarController;
}


@end
