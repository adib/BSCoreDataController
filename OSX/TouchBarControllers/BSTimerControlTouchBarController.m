//
//  BSTimerControlTouchBarController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/11/16.
//  Copyright © 2016 Basil Salad Software. All rights reserved.
//
#import "FoundationAdditionsMacros.h"

#import "SpeechTimerConstants.h"

#import "BSSpeechLog.h"

#import "BSSpeechTimerLogic.h"
#import "BSSpeechTimerDataController.h"
#import "BSTimeIntervalView.h"
#import "BSUserInterfaceDefaults.h"

#import "BSTimerControlTouchBarController.h"


const NSTouchBarItemIdentifier BSTouchBarItemTimerControlGroup = @"com.basilsalad.SpeechTimer.TouchBarButton-Group";
const NSTouchBarItemIdentifier BSTouchBarItemTimerControlStart = @"com.basilsalad.SpeechTimer.TouchBarButton-Start";
const NSTouchBarItemIdentifier BSTouchBarItemTimerControlStop = @"com.basilsalad.SpeechTimer.TouchBarButton-Stop";

const NSTouchBarItemIdentifier BSTouchBarItemTimerControlFlag = @"com.basilsalad.SpeechTimer.TouchBarButton-Flag";
const NSTouchBarItemIdentifier BSTouchBarItemTimerDisplay = @"com.basilsalad.SpeechTimer.TouchBarItem-TimerDisplay";

const NSTouchBarItemIdentifier BSTouchBarItemTimerControlSpeechType = @"com.basilsalad.SpeechTimer.TouchBarItem-SpeechType";
const NSTouchBarItemIdentifier BSTouchBarItemTimerControlOratorName = @"com.basilsalad.SpeechTimer.TouchBarItem-OratorName";

const NSTouchBarItemIdentifier BSTouchBarItemTimerControlShowControlWindow = @"com.basilsalad.SpeechTimer.TouchBarButton-ShowControlWindow";


@interface BSTimerControlTouchBarController ()

@property (nonatomic,weak) NSCustomTouchBarItem* startButtonItem;
@property (nonatomic,weak) NSCustomTouchBarItem* stopButtonItem;
@property (nonatomic,weak) NSCustomTouchBarItem* flagBarItem;

@property (nonatomic,weak) NSCustomTouchBarItem* timerDisplayItem;

@property (nonatomic,weak) NSCustomTouchBarItem* speechTypeItem;
@property (nonatomic,weak) NSCustomTouchBarItem* oratorNameItem;

@property (nonatomic) BOOL blinkActive;
@property (nonatomic,weak) NSTimer* blinkTimer;

@end

@interface NSObject (TimerControls)
-(void) showTimerControlsWindow:(id) sender;
@end

@implementation BSTimerControlTouchBarController

-(instancetype)init {
    if(self = [super init]) {
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self
               selector:@selector(dataAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:nil];
        [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
    }
    return self;
}

-(void)dealloc {
    [self.blinkTimer invalidate];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (NSTouchBar *)makeTouchBar {
    const BSTimerControlTouchBarMode touchBarMode = self.touchBarMode;
    NSTouchBar* touchBar = [NSTouchBar new];
    // BSTouchBarItemTimerControlGroup
    // BSTouchBarItemTimerControlGreen,BSTouchBarItemTimerControlRed
    
    NSMutableArray<NSTouchBarItemIdentifier>* defaultItems = [NSMutableArray arrayWithCapacity:8];
    [defaultItems addObject:BSTouchBarItemTimerControlGroup];
    [defaultItems addObject:BSTouchBarItemTimerControlSpeechType];
    [defaultItems addObject:BSTouchBarItemTimerControlOratorName];
    [defaultItems addObject:BSTouchBarItemTimerDisplay];

    [defaultItems addObject:NSTouchBarItemIdentifierFlexibleSpace];
    if (touchBarMode == BSTimerControlTouchBarModeBigDisplay) {
        [defaultItems addObject:BSTouchBarItemTimerControlShowControlWindow];
    } else {
        [defaultItems addObject:NSTouchBarItemIdentifierOtherItemsProxy];
    }
    [defaultItems addObject:BSTouchBarItemTimerControlFlag];
    
    touchBar.defaultItemIdentifiers = defaultItems;
    touchBar.principalItemIdentifier = BSTouchBarItemTimerDisplay;
    touchBar.delegate = self;
    return touchBar;
}


-(void) reloadData {
    // TODO
}

-(void) updateDisplayWithTimeMark:(BSSpeechTimeMark) currentTimeMark
{
    NSCustomTouchBarItem* timerDisplayItem = self.timerDisplayItem;
    if(!timerDisplayItem) {
        return;
    }
    BSTimeIntervalView* timeIntervalView = (BSTimeIntervalView*) timerDisplayItem.view;
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    NSColor* textColor;
    NSColor* backgroundColor;
    switch (currentTimeMark) {
        case BSSpeechTimeMarkGreen:
            if (@available(macOS 10.14, *)) {
                textColor = [NSColor textBackgroundColor];
            } else {
                textColor = params[@"timerIndicatorGreenTextColor"] ;
            }
            backgroundColor = params[@"timerIndicatorGreenBackgroundColor"] ;
            break;
        case BSSpeechTimeMarkYellow:
            if (@available(macOS 10.14, *)) {
                textColor = [NSColor textBackgroundColor];
            } else {
                textColor = params[@"timerIndicatorYellowTextColor"];
            }
            backgroundColor = params[@"timerIndicatorYellowBackgroundColor"] ;
            break;
        case BSSpeechTimeMarkRed:
        case BSSpeechTimeMarkBlink:
            if (@available(macOS 10.14, *)) {
                textColor = [NSColor textBackgroundColor];
            } else {
                textColor = params[@"timerIndicatorRedTextColor"];
            }
            backgroundColor = params[@"timerIndicatorRedBackgroundColor"] ;
            break;
        case BSSpeechTimeMarkNone:
            textColor = [NSColor secondaryLabelColor];
            backgroundColor = [NSColor clearColor];
            break;
        case BSSpeechTimeMarkStarted:
            textColor = [NSColor labelColor];
            backgroundColor = [NSColor clearColor];
            break;
        default:
            textColor = nil;
            backgroundColor = nil;
            break;
    }
    
    if(textColor && backgroundColor) {
        timeIntervalView.textColor = textColor;
        timeIntervalView.layer.backgroundColor =  [backgroundColor CGColor];
    }
}


-(void) setNeedsUpdateButtonTexts {
    const SEL updateSel = @selector(updateButtonTexts:);
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:updateSel object:nil];
    [self performSelectorOnMainThread:updateSel withObject:nil waitUntilDone:NO];
}

#pragma mark Factory Methods


#pragma mark Notification Handlers

-(void) updateTimerLightsText:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    NSCustomTouchBarItem* timerDisplayItem = self.timerDisplayItem;
    if (timerDisplayItem) {
        BSTimeIntervalView* timeIntervalView = (BSTimeIntervalView*) timerDisplayItem.view;
        timeIntervalView.separatorDisplayed = timerLogic.showTimeSeparator;
        timeIntervalView.displayedTime = timerLogic.displayedTime;
    }
}


-(void) updateTimeMark:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    NSDictionary* userInfo = notification.userInfo;
    const BSSpeechTimeMark lastTimeMark = [userInfo[BSSpeechTimerLogicPreviousTimeMarkKey] intValue];
    const BSSpeechTimeMark currentTimeMark = [userInfo[BSSpeechTimerLogicCurrentTimeMarkKey] intValue];

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    NSCustomTouchBarItem* timerDisplayItem = self.timerDisplayItem;
    if (timerDisplayItem) {
        
        switch (lastTimeMark) {
            case BSSpeechTimeMarkBlink:
                [self.blinkTimer invalidate];
                self.blinkTimer = nil;
                break;
            default:
                break;
        }
        BSTimerControlTouchBarController __weak* weakSelf = self;
        const NSTimeInterval animationDuration = [params[@"timeIndicatorColorChangeAnimationInterval"] doubleValue];
        if (currentTimeMark == BSSpeechTimeMarkBlink) {
            NSTimer* blinkTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"timeIndicatorBlinkInterval"] doubleValue]/2 target:self selector:@selector(blinkFromTimer:) userInfo:nil repeats:YES];
            const NSTimeInterval tolerance = MIN(animationDuration,[params[@"timerIndicatorRefreshInterval"] doubleValue])/2;
            [blinkTimer setTolerance:tolerance];
            
            [self.blinkTimer invalidate];
            self.blinkTimer = blinkTimer;
        }

        [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
            BSTimerControlTouchBarController* strongSelf = weakSelf;
            if (!strongSelf) {
                return;
            }
            context.allowsImplicitAnimation = YES;
            context.duration = animationDuration;
            
            [strongSelf updateDisplayWithTimeMark:currentTimeMark];
        } completionHandler: nil];
    }
}


-(void) updateButtonTexts:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (!timerLogic || (notification && notification.object != timerLogic) ) {
        return;
    }
    
    
    NSCustomTouchBarItem* startButtonItem = self.startButtonItem;
    if (startButtonItem) {
        NSButton* btn = (NSButton*) startButtonItem.view;
          BSTimerControlButtonUpdateState(btn,timerLogic.greenButtonState);
    }
    NSCustomTouchBarItem* stopButtonItem = self.stopButtonItem;
    if (stopButtonItem) {
        NSButton* btn = (NSButton*) stopButtonItem.view;
        BSTimerControlButtonUpdateState(btn,timerLogic.redButtonState);
    }
    
    NSCustomTouchBarItem* speechTypeItem = self.speechTypeItem;
    if(speechTypeItem) {
        BSSpeechLog* speechLog = timerLogic.speechLog;
        NSTextField* speechTypeLabel = (NSTextField*) speechTypeItem.view;
        speechTypeLabel.stringValue = BSNotNilString(speechLog.speechTypeName);
    }
    NSCustomTouchBarItem* oratorNameItem = self.oratorNameItem;
    if(oratorNameItem) {
        BSSpeechLog* speechLog = timerLogic.speechLog;
        NSTextField* oratorNameLabel = (NSTextField*) oratorNameItem.view;
        oratorNameLabel.stringValue = BSNotNilString(speechLog.oratorName);
    }
}


-(void) dataAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    //self.speechTimerLogic = ctrl.speechTimerLogic;
    [self reloadData];
}

#pragma mark Timer Handler

-(void) blinkFromTimer:(NSTimer*) timer
{
    NSCustomTouchBarItem* timerDisplayItem = self.timerDisplayItem;
    if (!timerDisplayItem) {
        return;
    }

    BSTimeIntervalView* timeIntervalView = (BSTimeIntervalView*) timerDisplayItem.view;
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    BSTimerControlTouchBarController __weak* weakSelf = self;
    
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
        BSTimerControlTouchBarController* strongSelf = weakSelf;
        if (!strongSelf) {
            return;
        }
        context.allowsImplicitAnimation = YES;
        context.duration = [params[@"timeIndicatorBlinkInterval"] doubleValue] / 2;

        NSColor* textColor = params[@"timerIndicatorRedTextColor"];
        timeIntervalView.textColor = textColor;
        
        if (strongSelf.blinkActive) {
            // invert color
            timeIntervalView.layer.backgroundColor =  [params[@"timerIndicatorRedBackgroundColor"] CGColor];
        } else {
            timeIntervalView.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
        }
    } completionHandler:^{
        BSTimerControlTouchBarController* strongSelf = weakSelf;
        if (!strongSelf) {
            return;
        }

        strongSelf.blinkActive = !strongSelf.blinkActive;
    }];

}

#pragma mark NSTouchBarDelegate


- (nullable NSTouchBarItem *)touchBar:(NSTouchBar *)touchBar makeItemForIdentifier:(NSTouchBarItemIdentifier)identifier {
    
    NSCustomTouchBarItem* (^newActionButtonItem)(NSString*) = ^(NSString* itemID){
        NSCustomTouchBarItem* barItem = [[NSCustomTouchBarItem alloc] initWithIdentifier:itemID];
        NSButton* btn = [NSButton buttonWithTitle:@"" target:nil action:nil];
        btn.translatesAutoresizingMaskIntoConstraints = NO;
        barItem.view = btn;
        return barItem;
    };

    NSCustomTouchBarItem* (^newLabelItem)(NSString*) = ^(NSString* itemID){
        NSCustomTouchBarItem* barItem = [[NSCustomTouchBarItem alloc] initWithIdentifier:itemID];
        NSTextField* label = [NSTextField labelWithString:@""];
        label.translatesAutoresizingMaskIntoConstraints = NO;
        barItem.view = label;
        return barItem;
    };

    BSSpeechTimerLogic* const timerLogic = self.speechTimerLogic;
    const BSTimerControlTouchBarMode touchBarMode = self.touchBarMode;

    if([identifier isEqualToString:BSTouchBarItemTimerControlGroup]) {
        id timerControlTarget = self.timerControlTarget;
        
        NSCustomTouchBarItem* startBarItem = newActionButtonItem(BSTouchBarItemTimerControlStart);
        NSCustomTouchBarItem* stopBarItem = newActionButtonItem(BSTouchBarItemTimerControlStop);

        self.startButtonItem = startBarItem;
        self.stopButtonItem = stopBarItem;
        
        NSButton* startButton = (NSButton*) startBarItem.view;
        NSButton* stopButton = (NSButton*) stopBarItem.view;
        
        if (timerLogic) {
            BSTimerControlButtonUpdateState(startButton,timerLogic.greenButtonState);
            BSTimerControlButtonUpdateState(stopButton,timerLogic.redButtonState);
        }

        startButton.target = timerControlTarget;
        stopButton.target = timerControlTarget;
        
        startButton.action = @selector(greenButtonPressed:);
        stopButton.action = @selector(redButtonPressed:);
        
        NSGroupTouchBarItem* groupItem = [NSGroupTouchBarItem groupItemWithIdentifier:identifier items:@[startBarItem,stopBarItem]];
        groupItem.visibilityPriority = NSTouchBarItemPriorityHigh;
        [self setNeedsUpdateButtonTexts];
        return groupItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerControlFlag]) {
        NSCustomTouchBarItem* barItem = newActionButtonItem(BSTouchBarItemTimerControlFlag);
        barItem.visibilityPriority = NSTouchBarItemPriorityNormal;
        
        NSButton* btn = (NSButton*) barItem.view;
        btn.image = [NSImage imageNamed:@"BSSignalButtonTemplate"];
        if (touchBarMode == BSTimerControlTouchBarModeBigDisplay) {
            btn.imagePosition = NSImageOnly;
        } else {
            btn.title = NSLocalizedString(@"Signal", @"Flag button");;
            btn.imagePosition = NSImageLeading;
        }
        [btn bind:@"enabled" toObject:self withKeyPath:@"speechTimerLogic.speechTimerControlWindow.visible" options:@{NSAllowsNullArgumentBindingOption: @YES}];

        btn.action = @selector(flagButtonPressed:);
        
        self.flagBarItem = barItem;
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerDisplay]) {
        const CGFloat minTimeDisplayWidth = 50;
        BSTimeIntervalView* timeDisplay = [[BSTimeIntervalView alloc] initWithFrame:NSMakeRect(0, 0, minTimeDisplayWidth, 30)];
        timeDisplay.wantsLayer = YES;
        timeDisplay.translatesAutoresizingMaskIntoConstraints = NO;
        timeDisplay.displayedTime = 0;
        
        timeDisplay.textColor = [NSColor secondaryLabelColor];
        timeDisplay.backgroundColor = [NSColor clearColor];

        NSLayoutConstraint* minWidth = [NSLayoutConstraint constraintWithItem:timeDisplay attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:minTimeDisplayWidth];
        [timeDisplay addConstraint:minWidth];
        
        NSCustomTouchBarItem* barItem = [[NSCustomTouchBarItem alloc] initWithIdentifier:identifier];
        barItem.visibilityPriority = NSTouchBarItemPriorityHigh;

        barItem.view = timeDisplay;
        self.timerDisplayItem = barItem;
        
        [self updateTimerDisplay:nil];
        BSSpeechLog* speechLog = self.speechTimerLogic.speechLog;
        if (speechLog) {
            [self updateDisplayWithTimeMark:speechLog.currentTimeMark];
        }
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerControlSpeechType]) {
        NSCustomTouchBarItem* barItem = newLabelItem(BSTouchBarItemTimerControlSpeechType);
        barItem.visibilityPriority = NSTouchBarItemPriorityNormal;
        NSTextField* speechTypeTextField = (NSTextField*) barItem.view;
        speechTypeTextField.font = [NSFont boldSystemFontOfSize:0];

        self.speechTypeItem = barItem;
        [self setNeedsUpdateButtonTexts];
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerControlOratorName]) {
        NSCustomTouchBarItem* barItem = newLabelItem(BSTouchBarItemTimerControlOratorName);
        barItem.visibilityPriority = NSTouchBarItemPriorityLow;

        self.oratorNameItem = barItem;
        [self setNeedsUpdateButtonTexts];
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerControlShowControlWindow]) {
        NSCustomTouchBarItem* barItem = newActionButtonItem(BSTouchBarItemTimerControlShowControlWindow);
        barItem.visibilityPriority = NSTouchBarItemPriorityLow;
        NSButton* btn = (NSButton*) barItem.view;
        btn.action = @selector(showTimerControlsWindow:);
        btn.image = [NSImage imageNamed:@"BSTimerControlsButtonTemplate"];
        if (touchBarMode == BSTimerControlTouchBarModeBigDisplay) {
            btn.imagePosition = NSImageOnly;
        } else {
            btn.title = NSLocalizedString(@"Controls", @"ControlWindow");
            btn.imagePosition = NSImageLeading;
        }

        return barItem;
    }
    return nil;
}

@end
