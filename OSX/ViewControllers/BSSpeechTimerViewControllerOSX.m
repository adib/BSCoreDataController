//
//  BSSpeechTimerViewControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 03-07-13.
//
//
#import "FoundationAdditionsMacros.h"
#import "UIExtras.h"
#import "FoundationAdditions.h"

#import "BSHumanInterfaceParameter.h"

#import "BSSpeechTimerViewControllerOSX.h"

@interface BSSpeechTimerViewControllerOSX ()

@end

@implementation BSSpeechTimerViewControllerOSX

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}


-(void)loadView
{
    BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
    
    NSView* view = [NSView new];
    NSTextField* timerIndicatorGreenLabel = [NSTextField new];
    NSTextField* timerIndicatorYellowLabel = [NSTextField new];
    NSTextField* timerIndicatorRedLabel = [NSTextField new];
    NSTextField* timerNumericDisplayLabel = [NSTextField new];
    NSProgressIndicator* timerProgressView = [NSProgressIndicator new];
    NSTextField* timerProgressStopLabel = [NSTextField new];
    NSButton* speechTypeSelectionButton = [NSButton new];
    NSButton* startButton = [NSButton new];
    NSButton* stopButton = [NSButton new];

    NSButton* speechTypeListButton = [NSButton new];
    NSButton* speechHistoryListButton = [NSButton new];
    NSButton* oratorNameButton = [NSButton new];

    [view setWantsLayer:YES];
    
    [view addSubview:timerIndicatorGreenLabel];
    [view addSubview:timerIndicatorYellowLabel];
    [view addSubview:timerIndicatorRedLabel];
    [view addSubview:timerNumericDisplayLabel];
    [view addSubview:timerProgressView];
    [view addSubview:timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:oratorNameButton];
    [view addSubview:startButton];
    [view addSubview:stopButton];
    
    self.view = view;
    self.timerIndicatorGreenLabel = timerIndicatorGreenLabel;
    self.timerIndicatorYellowLabel = timerIndicatorYellowLabel;
    self.timerIndicatorRedLabel = timerIndicatorRedLabel;
    self.timerNumericDisplayLabel = timerNumericDisplayLabel;
    self.timerProgressView = timerProgressView;
    self.timerProgressStopLabel = timerProgressStopLabel;
    self.timerProgressStopLabel = timerProgressStopLabel;
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    self.startButton = startButton;
    self.stopButton = stopButton;
    
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    self.oratorNameButton = oratorNameButton;

    [timerProgressView setStyle:NSProgressIndicatorBarStyle];
    timerProgressView.minValue = 1;
    timerProgressView.maxValue = 100;
    [timerProgressView setIndeterminate:YES];
    
    NSColor* defaultTextColor = params[@"defaultTextColor"];
    NSColor* defaultButtonBackgroundColor = params[@"defaultButtonBackgroundColor"];
    
    timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
    timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
    timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
    timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];

    timerNumericDisplayLabel.textColor = defaultTextColor;
    
    [speechTypeSelectionButton setButtonType:NSMomentaryLightButton];
    [startButton setButtonType:NSMomentaryLightButton];
    [stopButton setButtonType:NSMomentaryLightButton];
    [oratorNameButton setButtonType:NSMomentaryLightButton];
    
    void (^setupButton)() = ^(NSButton* button) {
        button.bezelStyle = NSRegularSquareBezelStyle;
        //NSButtonCell* cell = button.cell;
        //button.showsBorderOnlyWhileMouseInside = YES;
    };
    
    setupButton(speechTypeSelectionButton);
    setupButton(oratorNameButton);
    setupButton(startButton);
    setupButton(stopButton);
    
    speechTypeSelectionButton.target = self;
    speechTypeSelectionButton.action = @selector(handleSpeechTypeButton:);
    
    startButton.title = NSLocalizedString(@"Start",@"Start button label");
    stopButton.title = NSLocalizedString(@"Reset",@"Reset button label");
    speechTypeSelectionButton.title = NSLocalizedString(@"Speech Type",@"Speech type button label");
    oratorNameButton.title = NSLocalizedString(@"Orator Name", @"Orator Name Button Label");
    
    void (^setupLabel)() = ^(NSTextField* label) {
        [label setEditable:NO];
        [label setSelectable:NO];
        [label setBordered:NO];
        [label setBezeled:NO];
    };

    setupLabel(timerIndicatorGreenLabel);
    setupLabel(timerIndicatorYellowLabel);
    setupLabel(timerIndicatorRedLabel);
    setupLabel(timerNumericDisplayLabel);
    setupLabel(timerProgressStopLabel);
    
    
    timerNumericDisplayLabel.stringValue = @"0:00";
    timerIndicatorGreenLabel.stringValue = @"1:00";
    timerIndicatorYellowLabel.stringValue = @"2:00";
    timerIndicatorRedLabel.stringValue = @"3:00";
    timerProgressStopLabel.stringValue = @"3:30";

    // layout
    NSMutableDictionary* layoutMetrics = [params layoutMetrics];
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerNumericDisplayLabel,timerProgressView,timerProgressStopLabel,speechTypeSelectionButton,startButton,stopButton,speechTypeListButton,oratorNameButton);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, NSView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[NSView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];

    [timerIndicatorGreenLabel setContentHuggingPriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationVertical];
    [timerIndicatorYellowLabel setContentHuggingPriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationVertical];
    [timerIndicatorRedLabel setContentHuggingPriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationVertical];
    [timerNumericDisplayLabel setContentHuggingPriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationVertical];

    
    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-[timerNumericDisplayLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-[timerProgressView]-[timerProgressStopLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-[oratorNameButton]-[startButton]-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];


    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:[params[@"timerControlButtonWidthMultiplier"] floatValue] constant:0]];
    //
    // vertical constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerIndicatorRedLabel]-[timerIndicatorYellowLabel]-[timerIndicatorGreenLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerNumericDisplayLabel]-[timerProgressView]-[speechTypeSelectionButton]-[startButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    
    // height of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerNumericDisplayLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:[params [@"timerNumericDisplayHeightMultiplier"] floatValue]constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:startButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:oratorNameButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:oratorNameButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:startButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:oratorNameButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];


    [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

}

#pragma mark Action Handlers

-(void) handleOratorButton:(id) sender
{
    BSDebugLog(@"Orator button: %@",sender);
}

-(void) handleSpeechTypeButton:(id) sender
{
    BSDebugLog(@"Speech Type button: %@",sender);
    
}
@end
