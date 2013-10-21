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
#import "AppKitAdditions.h"
#import "BSTranslucentColorFilter.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechType.h"
#import "BSSpeechLog.h"

#import "BSTimeIntervalView.h"
#import "BSSpeechTimerDisplayWindow.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"
#import "RSVerticallyCenteredTextFieldCell.h"

@interface BSSpeechTimerDisplayWindowController ()<NSWindowDelegate>

@property (nonatomic,readonly,strong) NSTextField* oratorNameLabel;
@property (nonatomic,readonly,strong) NSTextField* speechTypeLabel;



@end

@implementation BSSpeechTimerDisplayWindowController {
    BOOL _showingFlagView;
}

-(void) handleLiftFlag:(NSTimer*) timer
{
    [self showFlag:NO];
}

#pragma mark Notification Handlers

-(void) updateTimerLightsText:(NSNotification*) notification
{
    [super updateTimerLightsText:notification];
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    BSSpeechType* speechType = timerLogic.speechType;
    //self.speechTypeLabel.stringValue = BSNotNilString(speechType.speechTypeName);
}

-(void) updateButtonTexts:(NSNotification*) notification
{
    // superclass implenetation is empty.
    BSSpeechLog* speechLog = self.speechTimerLogic.speechLog;
    if (speechLog) {
        //self.oratorNameLabel.stringValue = BSNotNilString(speechLog.oratorName);
    }
}


-(void) handleShowFlagNotification:(NSNotification*) notification
{
    if (notification.object != self.speechTimerLogic) {
        return;
    }
    // TODO: show the flag, wait a few seconds then unshow the flag.
    BSDebugLog(@"Show flag");
    if ([self showFlag:YES]) {
        NSTimeInterval showFlagDuration = 2;
        NSTimeInterval showFlagDurationTolerance = 1;
        NSTimer* timer = [NSTimer scheduledTimerWithTimeInterval:showFlagDuration target:self selector:@selector(handleLiftFlag:) userInfo:nil repeats:NO];
        if ([timer respondsToSelector:@selector(setTolerance:)]) {
            [timer setTolerance:showFlagDurationTolerance];
        }
    }
}


-(void)magnifyWithEvent:(NSEvent *)event
{
    NSWindow* window = self.window;
    NSRect windowFrame = window.frame;
    
    CGFloat newArea = windowFrame.size.width * windowFrame.size.height * (1+event.magnification);
    CGSize newSize;
    newSize.width = newArea / windowFrame.size.height;
    newSize.height = newArea / windowFrame.size.width;
    
    windowFrame.origin.x -= roundf((newSize.width - window.frame.size.width) / 2);
    windowFrame.origin.y -= roundf((newSize.height - window.frame.size.height) / 2);
    windowFrame.size.width = roundf(newSize.width);
    windowFrame.size.height = roundf(newSize.height);
    
    NSRect screeenFrame = window.screen.visibleFrame;
    BSRectSnapWithin(&windowFrame, screeenFrame);
    
    [window setFrame:windowFrame display:YES];
}


-(BOOL) showFlag:(BOOL) show
{
    if (_showingFlagView == show) {
        return NO;
    }
    
    /*
    NSView* flagView = self.flagView;
    if (show) {
        NSView* flagViewSuperview = self.window.contentView;
        [flagViewSuperview addSubview:flagView];

        NSMutableArray* layoutConstraints = [NSMutableArray new];
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(flagView);
        [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[flagView]|" options:0 metrics:0 views:viewBindings]];
        [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[flagView]|" options:0 metrics:0 views:viewBindings]];
        
        [flagViewSuperview addConstraints:layoutConstraints];
        self.flagViewConstraints = layoutConstraints;
    } else {
        NSView* flagViewSuperview = flagView.superview;
        [flagView removeFromSuperview];
        [flagViewSuperview removeConstraints:self.flagViewConstraints];
        self.flagViewConstraints = nil;
    }
     */
    NSView* view = self.window.contentView;
    if (show) {
        
        // TODO: replace this with Keyframe Animation.
        CABasicAnimation* (^createAnimation)() = ^(NSString* keyPath) {
            CABasicAnimation* animation = [CABasicAnimation animationWithKeyPath:keyPath];
            animation.duration = 1;
            animation.removedOnCompletion = YES;
            animation.autoreverses = YES;
            return animation;
        };
        
        CABasicAnimation* blurAnimation = createAnimation(@"filters.translucent.inputRadius");
        blurAnimation.fromValue = @(0);
        blurAnimation.toValue  = @(10);
        
        CABasicAnimation* colorAnimation = createAnimation(@"filters.translucent.inputColor");
        colorAnimation.fromValue = [[CIColor alloc] initWithColor:[NSColor clearColor]];
        colorAnimation.toValue = [CIColor colorWithRed:1 green:0 blue:0 alpha:0.5f];
        
        CALayer* layer = view.layer;
        [layer addAnimation:blurAnimation forKey:blurAnimation.keyPath];
        [layer addAnimation:colorAnimation forKey:colorAnimation.keyPath];


        [view.layer addAnimation:blurAnimation forKey:@"filters.blur.inputRadius"];
        BSTranslucentColorFilter* colorFilter = [BSTranslucentColorFilter new];
        [colorFilter setDefaults];
        [colorFilter setValue:[[CIColor alloc] initWithColor:[NSColor clearColor]] forKey:@"inputColor"];
        colorFilter.name = @"color";
        
        [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
            
        } completionHandler:^{
            //view.contentFilters = @[colorFilter,blurFilter];
        }];
    } else {
        // view.contentFilters = nil;
    }
    
    _showingFlagView = show;
    return YES;
}


#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        NSView* view = window.contentView;
        view.wantsLayer = YES;
        view.layerUsesCoreImageFilters = YES;
        
        BSTranslucentColorFilter* translucentFilter = [BSTranslucentColorFilter new];
        [translucentFilter setDefaults];
        [translucentFilter setValue:[[CIColor alloc] initWithColor:[NSColor clearColor]] forKey:@"inputColor"];
        [translucentFilter setValue:@(0) forKey:kCIInputRadiusKey];
        translucentFilter.name = @"translucent";

        view.layer.filters = @[translucentFilter];

        
        NSView* currentTimeView = self.currentTimeView;
        BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
        BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
        BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
        NSTextField* oratorNameLabel = self.oratorNameLabel;
        NSTextField* speechTypeLabel = self.speechTypeLabel;
        
        NSDictionary* labelBindingOptions =@{NSAllowsNullArgumentBindingOption: @YES,NSValidatesImmediatelyBindingOption:@YES};
        
        [speechTypeLabel bind:@"stringValue" toObject:self withKeyPath:@"speechTimerLogic.speechType.speechTypeName" options:labelBindingOptions];
        [oratorNameLabel bind:@"stringValue" toObject:self withKeyPath:@"speechTimerLogic.speechLog.oratorName" options:labelBindingOptions];
        // maybe binding the speech log isn't needed since the speech type definition in the log is copied from the speech type list.
        //[timerIndicatorGreenLabel bind:@"displayedTime" toObject:self withKeyPath:@"speechTimerLogic.speechLog.timeMarkGreen" options:labelBindingOptions];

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
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-1-[timerIndicatorGreenLabel]-[timerIndicatorYellowLabel]-[timerIndicatorRedLabel]-1-|" options:0 metrics:layoutMetrics views:viewBindings]];

        // time view
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]->=8-[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        /*
        NSLayoutConstraint* speechTypeLabelWidthConstraint = [NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.55f constant:0];
        speechTypeLabelWidthConstraint.priority = NSLayoutPriorityDefaultLow-5;
        [view addConstraint:speechTypeLabelWidthConstraint];
         */
        //[view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.2f constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.2f constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.2f constant:0]];

        // vertical layout
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-1-[timerIndicatorGreenLabel]-[currentTimeView]-[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.34f constant:0]];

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
        
        // --
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(handleShowFlagNotification:) name:BSSpeechTimerShowFlagNotification object:nil];
        
    }
    return self;
}


#pragma mark NSObject



+(instancetype) new
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSRect contentRect = NSMakeRect(30,30,300,200);
    
    NSRect contentViewRect = contentRect;
    contentViewRect.origin = NSZeroPoint; // NSFullScreenWindowMask
    
    NSWindow* window = [[BSSpeechTimerDisplayWindow alloc] initWithContentRect:contentRect styleMask:NSResizableWindowMask|NSClosableWindowMask|NSMiniaturizableWindowMask backing:NSBackingStoreBuffered defer:YES];
    
    window.opaque = NO;
    window.acceptsMouseMovedEvents = YES;
    window.backgroundColor = [NSColor clearColor];
    window.collectionBehavior |= NSWindowCollectionBehaviorFullScreenPrimary;
    
    window.movableByWindowBackground = YES;
    window.releasedWhenClosed = NO;
    
    BSSpeechTimerDisplayWindowController* ctrl = [[self alloc] initWithWindow:window];
    window.delegate = ctrl;

    return ctrl;
}


-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark Property Access


@synthesize oratorNameLabel = _oratorNameLabel;

-(NSTextField *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newDisplayLabel];
        _oratorNameLabel.alignment = NSRightTextAlignment;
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

#pragma mark Command Handlers

/*
- (void)performZoom:(id)sender
{
    [self.window zoom:sender];
}
 */

@end
