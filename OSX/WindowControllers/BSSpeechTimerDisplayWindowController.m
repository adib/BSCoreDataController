//
//  BSSpeechTimerDisplayWindowController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import <CoreImage/CoreImage.h>

#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSDisplayTextField.h"
#import "AppKitAdditions.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechType.h"
#import "BSSpeechLog.h"

#import "BSTimerControlTouchBarController.h"

#import "BSSpeechTimerControlWindowController.h"
#import "BSTimeIntervalView.h"
#import "BSSpeechTimerDisplayWindow.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"
#import "RSVerticallyCenteredTextFieldCell.h"
#import "BSLabel.h"

@interface BSSpeechTimerDisplayWindowController ()<NSWindowDelegate,NSUserInterfaceValidations>

@property (nonatomic,readonly,strong) BSLabel* oratorNameLabel;
@property (nonatomic,readonly,strong) BSLabel* speechTypeLabel;



@end

NSString* const kFlagBlurFilterName = @"blur";

@implementation BSSpeechTimerDisplayWindowController {
    NSBox* _flagView;
}

+(NSUInteger) defaultWindowStyleMask
{
    return NSWindowStyleMaskResizable|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable;
}


+(NSRect) defaultFrameRectForScreen:(NSScreen*) presentationScreen
{
    if (!presentationScreen) {
        presentationScreen = [NSScreen largestScreen];
    }
    NSScreen* mainScreen = [NSScreen mainScreen];
    NSRect timerDisplayFrame;
    NSRect screenFrame = [presentationScreen visibleFrame];
    if (presentationScreen == mainScreen) {
        // make room for the control window
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        const NSSize windowGap = [params[@"windowGapSize"] sizeValue];
        NSRect timerControlFrame = [BSSpeechTimerControlWindowController defaultFrameRectForScreen:mainScreen];
        timerDisplayFrame.origin.y = screenFrame.origin.y + windowGap.height;
        timerDisplayFrame.origin.x = screenFrame.origin.x + windowGap.width;
        timerDisplayFrame.size.width = screenFrame.size.width - windowGap.width * 3 - timerControlFrame.size.width;
        timerDisplayFrame.size.height = screenFrame.size.height - windowGap.height * 2;
    } else {
        // fill up (almost) the entire screen
        timerDisplayFrame = screenFrame;
    }
    return timerDisplayFrame;
}

-(BSTimerControlTouchBarController *)newTouchBarController
{
    BSTimerControlTouchBarController* ctrl = [BSTimerControlTouchBarController new];
    ctrl.touchBarMode = BSTimerControlTouchBarModeBigDisplay;
    return ctrl;
}

#pragma mark Notification Handlers

-(void) updateTimerLightsText:(NSNotification*) notification
{
    [super updateTimerLightsText:notification];
}

-(void) updateButtonTexts:(NSNotification*) notification
{
    // superclass implementation is empty.
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    BSSpeechLog* speechLog = timerLogic.speechLog;
    if (speechLog) {
        self.oratorNameLabel.stringValue = BSNotNilString(speechLog.oratorName);
        self.speechTypeLabel.stringValue = BSNotNilString(speechLog.speechTypeName);
    }
}


-(void) handleShowFlagNotification:(NSNotification*) notification
{
    if (notification.object != self.speechTimerLogic) {
        return;
    }
    
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    NSColor* flagColor;
    switch ([self.speechTimerLogic.speechLog currentTimeMark]) {
        case BSSpeechTimeMarkGreen:
            flagColor = params[@"timerIndicatorGreenBackgroundColor"];
            break;
        case BSSpeechTimeMarkYellow:
            flagColor = params[@"timerIndicatorYellowBackgroundColor"];
            break;
        case BSSpeechTimeMarkRed:
        case BSSpeechTimeMarkBlink:
        case BSSpeechTimeMarkStop:
            flagColor = params[@"timerIndicatorRedBackgroundColor"];
            break;
        default:
            flagColor = [NSColor whiteColor];
            break;
    }
    
    flagColor = [flagColor colorWithAlphaComponent:[params[@"timerFlagAlphaValue"] floatValue]];
    
    static CAMediaTimingFunction* animationTiming;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        animationTiming = [CAMediaTimingFunction functionWithControlPoints:0.1f :0.8f :0.4f :0.97f];
    });
    CABasicAnimation* (^createAnimation)(NSString*) = ^(NSString* keyPath) {
        CABasicAnimation* animation = [CABasicAnimation animationWithKeyPath:keyPath];
        animation.duration = [params[@"timerFlagShowInterval"] doubleValue];
        animation.removedOnCompletion = YES;
        animation.autoreverses = YES;
        animation.timingFunction = animationTiming;
        return animation;
    };
    
    NSString* blurRadiusKeyPath = [NSString stringWithFormat:@"backgroundFilters.%@.%@", kFlagBlurFilterName, kCIInputRadiusKey];
    CABasicAnimation* blurAnimation = createAnimation(blurRadiusKeyPath);
    blurAnimation.fromValue = @(0);
    blurAnimation.toValue  = @(10);
    

    CABasicAnimation* colorAnimation = createAnimation(@"backgroundColor");
    colorAnimation.fromValue = (__bridge id)[[NSColor clearColor] CGColor];
    colorAnimation.toValue = (__bridge id) [flagColor CGColor];

    CALayer* layer = _flagView.layer;
    [layer addAnimation:blurAnimation forKey:blurAnimation.keyPath];
    [layer addAnimation:colorAnimation forKey:colorAnimation.keyPath];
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



#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSView* contentView = [window contentView];
        NSRect bounds = [contentView bounds];
 
        NSView* view = nil;
        
        BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
        BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
        BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;

        
        //              http://inessential.com/2014/10/13/mac_vibrancy_tips
        // Can't get NSVisualEffectView to work with layer-backed views
        // thus just don't use it.
        
        // Make sure the effect view’s superview is not the first layer-backed view.
        // http://inessential.com/2014/10/ – rdar://18587102
        NSView* rootWrapper = [[NSView alloc] initWithFrame:bounds];
        rootWrapper.wantsLayer = NO;
        rootWrapper.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        CGFloat cornerRadius;
        if (@available(macOS 11, *)) {
            // macOS Big Sur's window borders has a 10 points corner radius. Let's match that.
            cornerRadius = 10;
            
            timerIndicatorGreenLabel.layer.cornerRadius = cornerRadius;
            timerIndicatorGreenLabel.layer.masksToBounds = YES;
            
            timerIndicatorYellowLabel.layer.cornerRadius = cornerRadius;
            timerIndicatorYellowLabel.layer.masksToBounds = YES;

            timerIndicatorRedLabel.layer.cornerRadius = cornerRadius;
            timerIndicatorRedLabel.layer.masksToBounds = YES;
        } else {
            cornerRadius = [params[@"defaultWindowShadowRadius"] floatValue];
        }
        NSBox* box = [[NSBox alloc] initWithFrame:bounds];
        box.boxType = NSBoxCustom;
        box.borderType = NSNoBorder;
        box.borderWidth = 0;
        box.cornerRadius = cornerRadius;
        box.borderColor = [NSColor clearColor];
        box.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        box.contentViewMargins = NSZeroSize;
        box.wantsLayer = YES;
        box.layer.cornerRadius = cornerRadius;
        
        [rootWrapper addSubview:box];
        [contentView addSubview:rootWrapper];
        
        NSBox* flagView = [[NSBox alloc] initWithFrame:bounds];
        flagView.boxType = NSBoxCustom;
        flagView.borderType = NSNoBorder;
        flagView.borderWidth = 0;
        flagView.cornerRadius = cornerRadius;
        flagView.borderColor = [NSColor clearColor];
        flagView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        flagView.contentViewMargins = NSZeroSize;
        
        flagView.wantsLayer = YES;
        CALayer* flagLayer = flagView.layer;
        flagLayer.backgroundColor = [[NSColor clearColor] CGColor];
        flagLayer.cornerRadius = cornerRadius;
        
        CIFilter* softLightFilter = [CIFilter filterWithName:@"CISoftLightBlendMode"];
        [softLightFilter setDefaults];
        flagView.compositingFilter = softLightFilter;

        CIFilter* blurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        [blurFilter setDefaults];
        [blurFilter setValue:@(0) forKey:kCIInputRadiusKey];
        blurFilter.name = kFlagBlurFilterName;
        
        // https://stackoverflow.com/a/18138742/199360
        CIFilter* clampFilter = [CIFilter filterWithName:@"CIAffineClamp"];
        [clampFilter setDefaults];
        CGAffineTransform xform = CGAffineTransformMakeScale(1.0, 1.0);
        [clampFilter setValue:[NSValue valueWithBytes:&xform
                                                   objCType:@encode(CGAffineTransform)]
                             forKey:kCIInputTransformKey];
        flagView.backgroundFilters = @[clampFilter, blurFilter];

        _flagView = flagView;
        
        [rootWrapper addSubview:flagView];

        if(NSAppKitVersionNumber >= NSAppKitVersionNumber10_10_5) {
            box.fillColor = [NSColor clearColor];

            NSVisualEffectView* fxView = [[NSVisualEffectView alloc] initWithFrame:bounds];
            fxView.blendingMode = NSVisualEffectBlendingModeBehindWindow;
            if(@available(macOS 10.14, *)) {
                fxView.material = NSVisualEffectMaterialUnderWindowBackground;
            } else {
                fxView.material = NSVisualEffectMaterialLight;
            }
            fxView.state = NSVisualEffectStateActive;
            fxView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
            [box addSubview:fxView];
            view = fxView;
        } else {
            box.fillColor = params[@"timerWindowBackgroundColor"];
            view = box;
        }
        
        window.opaque = NO;
        window.backgroundColor = [NSColor clearColor];
        
        NSDictionary* layoutMetrics = [params layoutMetrics];
        if ([view respondsToSelector:@selector(setLayerUsesCoreImageFilters:)]) {
            [view setLayerUsesCoreImageFilters:YES];
        }
        
        BSTimeIntervalView* currentTimeView = self.currentTimeView;
        BSLabel* oratorNameLabel = self.oratorNameLabel;
        BSLabel* speechTypeLabel = self.speechTypeLabel;
        
        NSView* timeIndicatorGap1 = [[NSView alloc] initWithFrame:NSZeroRect];
        NSView* timeIndicatorGap2 = [[NSView alloc] initWithFrame:NSZeroRect];
        
        [view addSubview:currentTimeView];
        [view addSubview:timerIndicatorGreenLabel];
        [view addSubview:timerIndicatorYellowLabel];
        [view addSubview:timerIndicatorRedLabel];
        [view addSubview:oratorNameLabel];
        [view addSubview:speechTypeLabel];
        
        [view addSubview:timeIndicatorGap1];
        [view addSubview:timeIndicatorGap2];

        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,oratorNameLabel,speechTypeLabel,timeIndicatorGap1,timeIndicatorGap2);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, NSView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[NSView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timeIndicatorGap1 attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timeIndicatorGap2 attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timeIndicatorGap1 attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timeIndicatorGap2 attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timeIndicatorGap1 attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timeIndicatorGap2 attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        CGFloat timeIndicatorGapMultiplier = [params[@"timeIndicatorGapMultiplier"] floatValue];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timeIndicatorGap2 attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:timeIndicatorGapMultiplier constant:0]];
        
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timeIndicatorGap2 attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:1]];
        
        // horizontal layout
        
        // timer indicator widths
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-1-[timerIndicatorGreenLabel]-0-[timeIndicatorGap1]-0-[timerIndicatorYellowLabel]-0-[timeIndicatorGap2]-0-[timerIndicatorRedLabel]-1-|" options:0 metrics:layoutMetrics views:viewBindings]];

        // time view
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]->=8-[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        NSLayoutConstraint* speechTypeLabelWidthConstraint = [NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationLessThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.55f constant:0];
        speechTypeLabelWidthConstraint.priority = NSLayoutPriorityDefaultLow-5;
        [view addConstraint:speechTypeLabelWidthConstraint];
        
        //[view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.2f constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.2f constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:0.2f constant:0]];

        // vertical layout
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-1-[timerIndicatorGreenLabel]-[currentTimeView]-[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.25f constant:0]];

        // timer indicator tops
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
        
        // timer indicator heights

        //[view addConstraint:[NSLayoutConstraint constraintWithItem:currentTimeView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.5f constant:0]];
        
        
        // orator constraints
        [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationLessThanOrEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.40f constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.1f constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

		// other stuff
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
        //[view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        
        [currentTimeView setContentHuggingPriority:NSLayoutPriorityFittingSizeCompression forOrientation:NSLayoutConstraintOrientationVertical];

        [speechTypeLabel setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
        [oratorNameLabel setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
        
        [speechTypeLabel setContentHuggingPriority:NSLayoutPriorityDefaultLow+20 forOrientation:NSLayoutConstraintOrientationVertical];
        [oratorNameLabel setContentHuggingPriority:NSLayoutPriorityDefaultLow+20 forOrientation:NSLayoutConstraintOrientationVertical];

        [speechTypeLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+20 forOrientation:NSLayoutConstraintOrientationVertical];
        [oratorNameLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+1 forOrientation:NSLayoutConstraintOrientationVertical];

        [speechTypeLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+20 forOrientation:NSLayoutConstraintOrientationHorizontal];
        [oratorNameLabel setContentCompressionResistancePriority:NSLayoutPriorityFittingSizeCompression+1 forOrientation:NSLayoutConstraintOrientationHorizontal];
        
        // --
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(handleShowFlagNotification:) name:BSSpeechTimerShowFlagNotification object:nil];
        [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
                
        CGFloat timeIndicatorHorizontalInsetRatio = [params[@"timeIndicatorHorizontalInsetRatio"] floatValue];
        timerIndicatorGreenLabel.horizontalInsetRatio  = timeIndicatorHorizontalInsetRatio;
        timerIndicatorYellowLabel.horizontalInsetRatio  = timeIndicatorHorizontalInsetRatio;
        timerIndicatorRedLabel.horizontalInsetRatio  = timeIndicatorHorizontalInsetRatio;
        
        NSMenu* windowMenu = [[NSMenu alloc] initWithTitle:@""];
        NSMenuItem* fullScreenInLargestScreenMenuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Enter Presentation Screen", @"Menu Item") action:@selector(fullScreenInLargestScreen:) keyEquivalent:@""];
        NSMenuItem* toggleFullScreenMenuItem = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Toggle Full Screen", @"Menu Item") action:@selector(toggleFullScreen:) keyEquivalent:@""];

        [windowMenu addItem:toggleFullScreenMenuItem];
        [windowMenu addItem:fullScreenInLargestScreenMenuItem];
        
        view.menu = windowMenu;

        [window invalidateShadow];

    }
    return self;
}


#pragma mark NSObject


+(instancetype) new
{
    NSRect timerDisplayFrame = [self defaultFrameRectForScreen:nil];
    const NSUInteger styleMask = [self defaultWindowStyleMask];
    NSRect contentRect = [NSWindow contentRectForFrameRect:timerDisplayFrame styleMask:styleMask];
    NSWindow* window = [[BSSpeechTimerDisplayWindow alloc] initWithContentRect:contentRect styleMask:styleMask backing:NSBackingStoreBuffered defer:YES];
    window.acceptsMouseMovedEvents = YES;
    window.collectionBehavior |= NSWindowCollectionBehaviorFullScreenPrimary;
    window.hasShadow = YES;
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

#pragma mark NSResponder

-(void)mouseDown:(NSEvent *)theEvent
{
    if ([theEvent clickCount] == 2) {
        NSWindow* window = [self window];
        dispatch_async(dispatch_get_main_queue(), ^{
            [window toggleFullScreen:self];
        });
        return;
    }
    [super mouseDown:theEvent];
}
#pragma mark Property Access


@synthesize oratorNameLabel = _oratorNameLabel;

-(BSLabel *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [BSLabel new];
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        if(NSAppKitVersionNumber >= NSAppKitVersionNumber10_13_4) {
            _oratorNameLabel.textColor = [NSColor textColor];
        } else {
            _oratorNameLabel.textColor = params[@"defaultTextColor"];
        }
        _oratorNameLabel.font = params[@"oratorNameFont"];
    }
    return _oratorNameLabel;
}

@synthesize speechTypeLabel = _speechTypeLabel;

-(BSLabel *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [BSLabel new];
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        if(NSAppKitVersionNumber >= NSAppKitVersionNumber10_13_4) {
            _speechTypeLabel.textColor = [NSColor textColor];
        } else {
            _speechTypeLabel.textColor = params[@"defaultTextColor"];
        }
        _speechTypeLabel.font = params[@"speechTypeFont"];
    }
    return _speechTypeLabel;
}



-(void)setSpeechTimerLogic:(BSSpeechTimerLogic *)speechTimerLogic
{
    BSSpeechTimerLogic* oldTimerLogic = self.speechTimerLogic;
    if (oldTimerLogic != speechTimerLogic) {
        if (oldTimerLogic) {
            [oldTimerLogic unbind:@"speechTimerControlWindow"];
        }
        [super setSpeechTimerLogic:speechTimerLogic];
        if (speechTimerLogic) {
            [speechTimerLogic bind:@"speechTimerControlWindow" toObject:self withKeyPath:@"window" options:@{NSAllowsNullArgumentBindingOption: @YES}];
        }
    }
}

#pragma mark NSWindowDelegate

- (BOOL)windowShouldClose:(id)sender
{
    return YES;
}

#pragma mark NSUserInterfaceValidation

- (BOOL)validateUserInterfaceItem:(id < NSValidatedUserInterfaceItem >)anItem
{
    SEL action = [anItem action];
    if (action == @selector(fullScreenInLargestScreen:)) {
        NSWindow* window = self.window;
        BOOL isFullScreen = (([window styleMask] & NSWindowStyleMaskFullScreen) == NSWindowStyleMaskFullScreen);
        if (isFullScreen) {
            return NO;
        }
        return [NSScreen screens].count > 1;
    }
    return [self respondsToSelector:action];
}


#pragma mark Command Handlers

/*
- (void)performZoom:(id)sender
{
    [self.window zoom:sender];
}
 */

-(IBAction)fullScreenInLargestScreen:(id)sender
{
    NSWindow* window = self.window;
    BOOL isFullScreen = (([window styleMask] & NSWindowStyleMaskFullScreen) == NSWindowStyleMaskFullScreen);
    if (isFullScreen) {
        return;
    }
    
    NSScreen* largestScreen = [NSScreen largestScreen];
    NSRect largestScreenFrame = [largestScreen visibleFrame];
    NSRect updatedWindowFrame = [window frame];
    BSRectSnapWithin(&updatedWindowFrame, largestScreenFrame);
    NSTimeInterval animationResizeTime = [window animationResizeTime:updatedWindowFrame];
    [window setFrame:updatedWindowFrame display:YES animate:YES];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t) round(NSEC_PER_SEC * animationResizeTime)), dispatch_get_main_queue(), ^{
        [window toggleFullScreen:sender];
    });
}

@end
