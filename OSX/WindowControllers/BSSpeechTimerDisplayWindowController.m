//
//  BSSpeechTimerDisplayWindowController.m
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
#import "BSSpeechTimerDisplayWindow.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "RSVerticallyCenteredTextFieldCell.h"

@interface BSSpeechTimerDisplayWindowController ()

@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorGreenLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorYellowLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorRedLabel;
@property (nonatomic,readonly,strong) NSTextField* oratorNameLabel;
@property (nonatomic,readonly,strong) NSTextField* speechTypeLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* currentTimeView;

@end

@implementation BSSpeechTimerDisplayWindowController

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

#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        
        NSView* contentView = window.contentView;
        NSRect contentViewBounds = contentView.frame;
        
        NSBox* (^createContainerBox)() = ^{
            NSBox* box = [[NSBox alloc] initWithFrame:contentViewBounds];
            box.boxType = NSBoxCustom;
            box.borderType = NSNoBorder;
            box.cornerRadius = [params[@"defaultWindowShadowRadius"] floatValue];
            box.borderColor = [NSColor clearColor];
            box.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
            return box;
        };
        NSBox* view1 = createContainerBox();
        view1.fillColor = params[@"timerWindowBackgroundColor"];
        [contentView addSubview:view1];
        
        NSBox* view2 = createContainerBox();
        view2.wantsLayer = YES;
        view2.fillColor = [NSColor clearColor];
        [view1 addSubview:view2];
        
        NSView* view = view2;
        
        NSView* currentTimeView = self.currentTimeView;
        currentTimeView.wantsLayer = YES;
        BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
        BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
        BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
        NSTextField* oratorNameLabel = self.oratorNameLabel;
        NSTextField* speechTypeLabel = self.speechTypeLabel;

        [view addSubview:currentTimeView];
        [view addSubview:timerIndicatorGreenLabel];
        [view addSubview:timerIndicatorYellowLabel];
        [view addSubview:timerIndicatorRedLabel];
        [view addSubview:oratorNameLabel];
        [view addSubview:speechTypeLabel];


        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,oratorNameLabel,speechTypeLabel);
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
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]-[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        NSLayoutConstraint* speechTypeLabelWidthConstraint = [NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.55f constant:0];
        speechTypeLabelWidthConstraint.priority = NSLayoutPriorityDefaultLow-5;
        [view addConstraint:speechTypeLabelWidthConstraint];

        // vertical layout
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerIndicatorGreenLabel]-[currentTimeView]-[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.3 constant:0]];

        // timer indicator tops
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
        
        // timer indicator heights

        [view addConstraint:[NSLayoutConstraint constraintWithItem:currentTimeView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.5 constant:0]];


		// other stuff
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [speechTypeLabel setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
        [oratorNameLabel setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
        
        [speechTypeLabel setContentHuggingPriority:NSLayoutPriorityFittingSizeCompression+1 forOrientation:NSLayoutConstraintOrientationVertical];
        [oratorNameLabel setContentHuggingPriority:NSLayoutPriorityFittingSizeCompression+1 forOrientation:NSLayoutConstraintOrientationVertical];
        
        [speechTypeLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+20 forOrientation:NSLayoutConstraintOrientationVertical];
        [oratorNameLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+1 forOrientation:NSLayoutConstraintOrientationVertical];

        [speechTypeLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+20 forOrientation:NSLayoutConstraintOrientationHorizontal];
        [oratorNameLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+1 forOrientation:NSLayoutConstraintOrientationHorizontal];
    }
    return self;
}


#pragma mark NSObject



+(instancetype) new
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
 
    CIFilter* contentLayerBackgroundColorFilter = [CIFilter filterWithName:@"CIConstantColorGenerator"];
    [contentLayerBackgroundColorFilter setDefaults];
    [contentLayerBackgroundColorFilter setValue:[[CIColor alloc] initWithColor:params[@"timerWindowBackgroundColor"]] forKey:@"inputColor"];

    NSRect contentRect = NSMakeRect(30,30,300,200);
    
    NSRect contentViewRect = contentRect;
    contentViewRect.origin = NSZeroPoint; // NSFullScreenWindowMask
    
    NSWindow* window = [[BSSpeechTimerDisplayWindow alloc] initWithContentRect:contentRect styleMask:NSResizableWindowMask backing:NSBackingStoreBuffered defer:YES];
    
    window.opaque = NO;
    window.acceptsMouseMovedEvents = YES;
    window.backgroundColor = [NSColor clearColor];
    window.collectionBehavior |= NSWindowCollectionBehaviorFullScreenPrimary;
    
    window.movableByWindowBackground = YES;
    window.releasedWhenClosed = NO;
    
    BSSpeechTimerDisplayWindowController* ctrl = [[self alloc] initWithWindow:window];
    //window.delegate = ctrl;

    return ctrl;
}


-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark Property Access

@synthesize timerIndicatorGreenLabel = _timerIndicatorGreenLabel;

-(BSTimeIntervalView *)timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];    
    }
    return _timerIndicatorGreenLabel;
}

@synthesize timerIndicatorYellowLabel = _timerIndicatorYellowLabel;

-(BSTimeIntervalView *)timerIndicatorYellowLabel
{
    if (!_timerIndicatorYellowLabel) {
        _timerIndicatorYellowLabel = [self newTimerIndicatorLabel];
    }
    return _timerIndicatorYellowLabel;
}

@synthesize timerIndicatorRedLabel = _timerIndicatorRedLabel;

-(BSTimeIntervalView *)timerIndicatorRedLabel
{
    if (!_timerIndicatorRedLabel) {
        _timerIndicatorRedLabel = [self newTimerIndicatorLabel];
    }
    return _timerIndicatorRedLabel;
}

@synthesize oratorNameLabel = _oratorNameLabel;

-(NSTextField *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newDisplayLabel];
    }
    return _oratorNameLabel;
}

@synthesize speechTypeLabel = _speechTypeLabel;

-(NSTextField *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [self newDisplayLabel];
    }
    return _speechTypeLabel;
}

@synthesize currentTimeView = _currentTimeView;

-(BSTimeIntervalView *)currentTimeView
{
    if (!_currentTimeView) {
        _currentTimeView = [[BSTimeIntervalView alloc] initWithFrame:NSZeroRect];
        _currentTimeView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _currentTimeView;
}
@end
