//
//  BSSpeechTimerControlWindowController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSDisplayTextField.h"

#import "BSTimeIntervalView.h"

#import "BSSpeechTimerControlWindowController.h"

@interface BSSpeechTimerControlWindowController ()<NSWindowDelegate>

@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorGreenLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorYellowLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorRedLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* currentTimeView;

@property (nonatomic,readonly,strong) NSTextField* oratorNameLabel;
@property (nonatomic,readonly,strong) NSComboBox* oratorNameComboBox;

@property (nonatomic,readonly,strong) NSTextField* speechTypeLabel;
@property (nonatomic,readonly,strong) NSComboBox* speechTypeComboBox;

@property (nonatomic,readonly,strong) NSTextField* timerBlinkTimeLabel;
@property (nonatomic,readonly,strong) NSProgressIndicator* timerProgressIndicator;
@property (nonatomic,readonly,strong) NSButton* startButton;
@property (nonatomic,readonly,strong) NSButton* stopButton;
@property (nonatomic,readonly,strong) NSButton* flagButton;
@end

@implementation BSSpeechTimerControlWindowController

-(BSTimeIntervalView*) newTimerIndicatorLabel
{
    BSTimeIntervalView* label = [[BSTimeIntervalView alloc] initWithFrame:NSZeroRect];
    // TODO: initialize?
    return label;
}

-(NSTextField*) newDisplayLabel
{
    BSDisplayTextField* label = [[BSDisplayTextField alloc] initWithFrame:NSZeroRect];
    label.adjustsFontSizeToFitWidth = YES;
    [label setEditable:NO];
    [label setBezeled:NO];
    [label setBordered:NO];
    //[label setCell:[RSVerticallyCenteredTextFieldCell new]];
    [label.cell setUsesSingleLineMode:YES];
    label.stringValue = @"Blah Blah";
    return label;
}

-(NSComboBox*) newComboBox
{
    NSComboBox* box = [[NSComboBox alloc] initWithFrame:NSZeroRect];
    return box;
}

-(NSButton*) newActionButton
{
    NSButton* btn = [[NSButton alloc] initWithFrame:NSZeroRect];
    btn.buttonType = NSMomentaryLightButton;
    return btn;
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
        NSComboBox* speechTypeComboBox = self.speechTypeComboBox;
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
        [view addSubview:speechTypeComboBox];
        
        [view addSubview:startButton];
        [view addSubview:stopButton];
        [view addSubview:flagButton];
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerProgressIndicator,timerBlinkTimeLabel,speechTypeLabel,speechTypeComboBox,oratorNameLabel,oratorNameComboBox,startButton,stopButton,flagButton);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, NSView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[NSView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];

        // horizontal layout
        
        // timer indicator widths
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-[timerIndicatorYellowLabel]-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        // time view
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerProgressIndicator]-[timerBlinkTimeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameComboBox]|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeComboBox]|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[startButton]-[stopButton]-[flagButton]|" options:0 metrics:layoutMetrics views:viewBindings]];

        // vertical layout
        
        // timer indicator tops
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:currentTimeView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1.62f constant:0]];

        // progress bar
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerBlinkTimeLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressIndicator attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        // button rows at bottom
        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:flagButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerIndicatorGreenLabel]-[currentTimeView]-[timerProgressIndicator]-[oratorNameLabel]-[oratorNameComboBox]-[speechTypeLabel]-[speechTypeComboBox]-[startButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        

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

#pragma mark Property Access


@synthesize timerIndicatorGreenLabel = _timerIndicatorGreenLabel;

-(BSTimeIntervalView *)timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];
        _timerIndicatorGreenLabel.displayedTime = 60;
    }
    return _timerIndicatorGreenLabel;
}

@synthesize timerIndicatorYellowLabel = _timerIndicatorYellowLabel;

-(BSTimeIntervalView *)timerIndicatorYellowLabel
{
    if (!_timerIndicatorYellowLabel) {
        _timerIndicatorYellowLabel = [self newTimerIndicatorLabel];
        _timerIndicatorYellowLabel.displayedTime = 90;

    }
    return _timerIndicatorYellowLabel;
}

@synthesize timerIndicatorRedLabel = _timerIndicatorRedLabel;

-(BSTimeIntervalView *)timerIndicatorRedLabel
{
    if (!_timerIndicatorRedLabel) {
        _timerIndicatorRedLabel = [self newTimerIndicatorLabel];
        _timerIndicatorRedLabel.displayedTime = 120;

    }
    return _timerIndicatorRedLabel;
}

@synthesize currentTimeView = _currentTimeView;

-(BSTimeIntervalView *)currentTimeView
{
    if (!_currentTimeView) {
        _currentTimeView = [[BSTimeIntervalView alloc] initWithFrame:NSZeroRect];
        _currentTimeView.displayedTime = 150;
    }
    return _currentTimeView;
}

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

@synthesize speechTypeComboBox = _speechTypeComboBox;

-(NSComboBox *)speechTypeComboBox
{
    if (!_speechTypeComboBox) {
        _speechTypeComboBox = [self newComboBox];
    }
    return _speechTypeComboBox;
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

@end
