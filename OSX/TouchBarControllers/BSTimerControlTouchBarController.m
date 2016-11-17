//
//  BSTimerControlTouchBarController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/11/16.
//  Copyright © 2016 Basil Salad Software. All rights reserved.
//
#import "SpeechTimerConstants.h"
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
    }
    return self;
}

-(void)dealloc {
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
    
    
}


-(void) updateTimeMark:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    
}


-(void) updateButtonTexts:(NSNotification*) notification
{
    // no-op
}

-(void) dataAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    self.speechTimerLogic = ctrl.speechTimerLogic;
    [self reloadData];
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
        
        NSCustomTouchBarItem* startBarItem = newActionButtonItem(BSTouchBarItemTimerControlStart);
        NSCustomTouchBarItem* stopBarItem = newActionButtonItem(BSTouchBarItemTimerControlStop);

        self.startButtonItem = startBarItem;
        self.stopButtonItem = stopBarItem;

        if (timerLogic) {
            BSTimerControlButtonUpdateState((NSButton*)startBarItem.view,timerLogic.greenButtonState);
            BSTimerControlButtonUpdateState((NSButton*)stopBarItem.view,timerLogic.redButtonState);
        }
        
        NSGroupTouchBarItem* groupItem = [NSGroupTouchBarItem groupItemWithIdentifier:identifier items:@[startBarItem,stopBarItem]];
        groupItem.visibilityPriority = NSTouchBarItemPriorityHigh;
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

        self.flagBarItem = barItem;
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerDisplay]) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        const CGFloat minTimeDisplayWidth = 50;
        BSTimeIntervalView* timeDisplay = [[BSTimeIntervalView alloc] initWithFrame:NSMakeRect(0, 0, minTimeDisplayWidth, 30)];
        
        timeDisplay.translatesAutoresizingMaskIntoConstraints = NO;
        timeDisplay.displayedTime = 120;
        
        timeDisplay.textColor = params[@"timerIndicatorGreenTextColor"];
        
        timeDisplay.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"] ;

        CALayer* timeDisplayLayer = timeDisplay.layer;
        timeDisplayLayer.cornerRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
        timeDisplayLayer.borderColor = [params[@"timerIndicatorGreenBackgroundColor"] CGColor];
        timeDisplayLayer.borderWidth = [params[@"timerIndicatorBorderWidth"] floatValue];

        
        NSLayoutConstraint* minWidth = [NSLayoutConstraint constraintWithItem:timeDisplay attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:minTimeDisplayWidth];
        [timeDisplay addConstraint:minWidth];
        
        NSCustomTouchBarItem* barItem = [[NSCustomTouchBarItem alloc] initWithIdentifier:identifier];
        barItem.visibilityPriority = NSTouchBarItemPriorityHigh;

        barItem.view = timeDisplay;
        self.timerDisplayItem = barItem;
        return barItem;
        // + (instancetype)wrappingLabelWithString:(NSString *)stringValue NS_SWIFT_NAME(init(wrappingLabelWithString:)) NS_AVAILABLE_MAC(10_12);

    } else if([identifier isEqualToString:BSTouchBarItemTimerControlSpeechType]) {
        NSCustomTouchBarItem* barItem = newLabelItem(BSTouchBarItemTimerControlSpeechType);
        barItem.visibilityPriority = NSTouchBarItemPriorityNormal;
        NSTextField* speechTypeTextField = (NSTextField*) barItem.view;
        speechTypeTextField.stringValue = @"Speech Type";
        self.speechTypeItem = barItem;
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerControlOratorName]) {
        NSCustomTouchBarItem* barItem = newLabelItem(BSTouchBarItemTimerControlOratorName);
        barItem.visibilityPriority = NSTouchBarItemPriorityLow;

        NSTextField* speechTypeTextField = (NSTextField*) barItem.view;
        speechTypeTextField.stringValue = @"Orator Name";
        self.speechTypeItem = barItem;
        return barItem;
    } else if([identifier isEqualToString:BSTouchBarItemTimerControlShowControlWindow]) {
        NSCustomTouchBarItem* barItem = newActionButtonItem(BSTouchBarItemTimerControlShowControlWindow);
        barItem.visibilityPriority = NSTouchBarItemPriorityLow;
        NSButton* btn = (NSButton*) barItem.view;
        // TODO: make another image for timer controls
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
