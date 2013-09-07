//
//  BSSpeechTimerControlWindowController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <QuartzCore/QuartzCore.h>

#import "FoundationAdditions.h"
#import "AppKitAdditions.h"

#import "BSSpeechType.h"

#import "BSUserInterfaceDefaults.h"
#import "BSDisplayTextField.h"
#import "BSSpeechTimerLogic.h"
#import "BSTimeIntervalView.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"

@interface BSSpeechTimerControlWindowController ()<NSWindowDelegate>


@property (nonatomic,readonly,strong) NSTextField* oratorNameLabel;
@property (nonatomic,readonly,strong) NSComboBox* oratorNameComboBox;

@property (nonatomic,readonly,strong) NSTextField* speechTypeLabel;
@property (nonatomic,readonly,strong) NSPopUpButton* speechTypePopUpButton;

@property (nonatomic,readonly,strong) NSTextField* timerBlinkTimeLabel;
@property (nonatomic,readonly,strong) NSProgressIndicator* timerProgressIndicator;
@property (nonatomic,readonly,strong) NSButton* startButton;
@property (nonatomic,readonly,strong) NSButton* stopButton;
@property (nonatomic,readonly,strong) NSButton* flagButton;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;

@end


@implementation BSSpeechTimerControlWindowController


-(void) loadSpeechTypesSelection
{
    BSDebugLog(@"load speech types");
    NSManagedObjectContext* objectContext = [self managedObjectContext];
    if (!objectContext) {
        BSDebugLog(@"Nil object context");
        return;
    }
    NSPopUpButton* speechTypePopupButton = self.speechTypePopUpButton;
    NSMenu* speechTypeMenu = speechTypePopupButton.menu;
    [speechTypeMenu removeAllItems];
    NSMenuItem* selectedItem = nil;
    BSSpeechType* selectedSpeechType = self.selectedSpeechType;
    NSArray* lst = [BSSpeechType listInManagedObjectContext:objectContext];
    for (BSSpeechType* speechType in lst) {
        NSMenuItem* menuItem = [[NSMenuItem alloc] initWithTitle:BSNotNilString(speechType.speechTypeName) action:@selector(selectSpeechType:) keyEquivalent:@""];
        menuItem.target = self;
        menuItem.representedObject = speechType;
        [speechTypeMenu addItem:menuItem];
        if (speechType == selectedSpeechType) {
            selectedItem = menuItem;
        }
    }
    if (selectedItem) {
        [speechTypePopupButton selectItem:selectedItem];
    }
}



#pragma mark Factory Methods

-(NSComboBox*) newComboBox
{
    NSComboBox* box = [[NSComboBox alloc] initWithFrame:NSZeroRect];
    return box;
}

-(NSButton*) newActionButton
{
    NSButton* btn = [[NSButton alloc] initWithFrame:NSZeroRect];
    //btn.buttonType = NSMomentaryChangeButton;
    btn.bezelStyle = NSTexturedRoundedBezelStyle;
    return btn;
}

#pragma mark Notification Handlers

-(void) updateButtonTexts:(NSNotification*) notification
{
    //BSSpeechTimerLogicUpdateButtonTextsNotification
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    BSSpeechTimerLogic* logic = self.speechTimerLogic;
    /*
     [self.startButton setTitle:logic.greenButtonText forState:UIControlStateNormal];
     [self.stopButton setTitle:logic.redButtonText forState:UIControlStateNormal];
     
     // prevent auto-create
     if (_speechTypeSelectionButton) {
     BSSpeechLog* speechLog = logic.speechLog;
     
     // construct speech type
     NSDictionary* speechTypeAttributes = @{
     NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline],
     NSForegroundColorAttributeName : self.view.window.tintColor,
     };
     NSMutableAttributedString* speechTypeString = [[NSMutableAttributedString alloc] initWithString:BSNotNilString(speechLog.speechTypeName) attributes:speechTypeAttributes];
     
     NSString* oratorName = logic.speechLog.oratorName;
     if (oratorName.length > 0) {
     NSDictionary* oratorNameAttributes = @{
     NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline],
     NSForegroundColorAttributeName : params[@"defaultTextColor"],
     };
     NSAttributedString* oratorNameString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@",oratorName] attributes:oratorNameAttributes];
     [speechTypeString appendAttributedString:oratorNameString];
     _speechTypeSelectionButton.titleLabel.numberOfLines = 2;
     } else {
     _speechTypeSelectionButton.titleLabel.numberOfLines = 1;
     }
     [_speechTypeSelectionButton setAttributedTitle:speechTypeString forState:UIControlStateNormal];
     }
     */
}

-(void) updateTimerDisplay:(NSNotification*) notification
{
    [super updateTimerDisplay:notification];
    // TODO: update progress view.
}


#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
        window.title = NSLocalizedString(@"Timer Controls",@"Window Title");
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        
        NSView* view = window.contentView;

        NSView* currentTimeView = self.currentTimeView;
        BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
        BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
        BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
        NSProgressIndicator* timerProgressIndicator = self.timerProgressIndicator;
        NSTextField* oratorNameLabel = self.oratorNameLabel;
        NSComboBox* oratorNameComboBox = self.oratorNameComboBox;
        NSTextField* speechTypeLabel = self.speechTypeLabel;
        NSPopUpButton* speechTypePopUpButton = self.speechTypePopUpButton;
        NSTextField* timerBlinkTimeLabel = self.timerBlinkTimeLabel;
        
        NSButton* startButton = self.startButton;
        NSButton* stopButton = self.stopButton;
        NSButton* flagButton = self.flagButton;

        [view addSubview:timerIndicatorGreenLabel];
        [view addSubview:timerIndicatorYellowLabel];
        [view addSubview:timerIndicatorRedLabel];

        [view addSubview:currentTimeView];
        [view addSubview:timerProgressIndicator];
        [view addSubview:timerBlinkTimeLabel];
        
        [view addSubview:oratorNameLabel];
        [view addSubview:oratorNameComboBox];
        
        [view addSubview:speechTypeLabel];
        [view addSubview:speechTypePopUpButton];
        
        [view addSubview:startButton];
        [view addSubview:stopButton];
        [view addSubview:flagButton];
        
        oratorNameComboBox.nextKeyView = speechTypePopUpButton;
        speechTypePopUpButton.nextKeyView = startButton;
        startButton.nextKeyView = stopButton;
        stopButton.nextKeyView = flagButton;
        
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerProgressIndicator,timerBlinkTimeLabel,speechTypeLabel,speechTypePopUpButton,oratorNameLabel,oratorNameComboBox,startButton,stopButton,flagButton);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, NSView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[NSView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];

        // horizontal layout
        
        // timer indicator widths
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[timerIndicatorGreenLabel]-[timerIndicatorYellowLabel]-[timerIndicatorRedLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        // time view
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[timerProgressIndicator]-[timerBlinkTimeLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[oratorNameLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[oratorNameComboBox]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[speechTypeLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[speechTypePopUpButton]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[startButton]-[stopButton]-[flagButton]-|" options:0 metrics:layoutMetrics views:viewBindings]];

        // vertical layout
        
        // timer indicator tops
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationLessThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        
        [view addConstraint:[NSLayoutConstraint constraintWithItem:currentTimeView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1.62f constant:0]];

        // progress bar
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerBlinkTimeLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressIndicator attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        // button rows at bottom
        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:flagButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-defaultVerticalMarginMetric-[timerIndicatorGreenLabel]-0-[currentTimeView]-0-[timerProgressIndicator]-[oratorNameLabel]-[oratorNameComboBox]-[speechTypeLabel]-[speechTypePopUpButton]-[startButton]-defaultVerticalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        // ---
        
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:timerLogic];
    }
    return self;
}


+(instancetype) new
{
    NSRect contentRect = NSMakeRect(30,30,300,486);

    NSPanel* window = [[NSPanel alloc] initWithContentRect:contentRect styleMask:NSTitledWindowMask|NSUtilityWindowMask|NSClosableWindowMask|NSResizableWindowMask| NSMiniaturizableWindowMask backing:NSBackingStoreBuffered defer:YES];
    BSSpeechTimerControlWindowController* ctrl = [[self alloc] initWithWindow:window];
    window.delegate = ctrl;
    return ctrl;
}

#pragma mark NSWindowController

-(void)setDocument:(NSDocument *)document
{
    [super setDocument:document];
    if (document) {
        [self loadSpeechTypesSelection];
    }
}

#pragma mark Property Access


@synthesize oratorNameLabel = _oratorNameLabel;

-(NSTextField *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newDisplayLabel];
        _oratorNameLabel.stringValue = NSLocalizedString(@"Orator",@"Orator Name Label");
    }
    return _oratorNameLabel;
}

@synthesize oratorNameComboBox = _oratorNameComboBox;

-(NSComboBox *)oratorNameComboBox
{
    if (!_oratorNameComboBox) {
        _oratorNameComboBox = [self newComboBox];
    }
    return _oratorNameComboBox;
}

@synthesize speechTypeLabel = _speechTypeLabel;

-(NSTextField *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [self newDisplayLabel];
        _speechTypeLabel.stringValue = NSLocalizedString(@"Speech Type", @"Speech Type Label");
    }
    return _speechTypeLabel;
}

@synthesize speechTypePopUpButton = _speechTypePopUpButton;

-(NSPopUpButton *)speechTypePopUpButton
{
    if (!_speechTypePopUpButton) {
        _speechTypePopUpButton = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
        
    }
    return _speechTypePopUpButton;
}

@synthesize timerBlinkTimeLabel = _timerBlinkTimeLabel;

-(NSTextField *)timerBlinkTimeLabel
{
    if (!_timerBlinkTimeLabel) {
        _timerBlinkTimeLabel = [self newDisplayLabel];
        _timerBlinkTimeLabel.stringValue = @"3:50"; // TODO: remove this
    }
    return _timerBlinkTimeLabel;
}

@synthesize timerProgressIndicator = _timerProgressIndicator;

-(NSProgressIndicator *)timerProgressIndicator
{
    if (!_timerProgressIndicator) {
        _timerProgressIndicator = [[NSProgressIndicator alloc] initWithFrame:NSZeroRect];
        _timerProgressIndicator.style = NSProgressIndicatorBarStyle;
        _timerProgressIndicator.displayedWhenStopped = YES;
        _timerProgressIndicator.usesThreadedAnimation = NO;
    }
    return _timerProgressIndicator;
}

@synthesize startButton = _startButton;

-(NSButton *)startButton
{
    if (!_startButton) {
    
        _startButton = [self newActionButton];
        _startButton.target = self;
        _startButton.action = @selector(greenButtonPressed:);
        
        // coloring the button using CIMonochromeFilter doesn't work well with gray buttons – only shows tint color when clicked
        _startButton.title = NSLocalizedString(@"Start", @"Start Button");
    }
    return _startButton;
}

@synthesize stopButton = _stopButton;


-(NSButton *)stopButton
{
    if (!_stopButton) {
        _stopButton = [self newActionButton];
        _stopButton.title = NSLocalizedString(@"Stop", @"Stop Button");
        _stopButton.target = self;
        _stopButton.action = @selector(redButtonPressed:);
    }
    return _stopButton;
}


@synthesize flagButton = _flagButton;

-(NSButton *)flagButton
{
    if (!_flagButton) {
        _flagButton = [self newActionButton];
        _flagButton.title = NSLocalizedString(@"Flag", @"Flag button");
    }
    return _flagButton;
}

#pragma mark NSComboBoxDataSource

#pragma mark NSWindowDelegate


#pragma mark Action Handlers

-(void) greenButtonPressed:(id) sender
{
    BSDebugLog(@"Green button: %@",sender);
}


-(void) redButtonPressed:(id) sender
{
    BSDebugLog(@"Red Button: %@",sender);
}


-(void) selectSpeechType:(id) sender
{
    BSSpeechType* selected = BSDiveRepresentedObject(sender, [BSSpeechType class]);
    BSDebugLog(@"%@ %@ %@",NSStringFromSelector(_cmd),sender,selected);
}

@end
