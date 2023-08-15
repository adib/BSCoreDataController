//
//  BSSpeechTimerViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//
#import <float.h>
#import <CoreImage/CoreImage.h> 
#import <AudioToolbox/AudioToolbox.h>


#import "BSContentFitButton.h"

#import "SpeechTimerConstants.h"
#import "BSTimeIntervalView.h"
#import "FoundationAdditions.h"
#import "UIKitAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerViewControllerIOS.h"
#import "BSSpeechTimerViewControllerIOS_Private.h"
#import "UIExtras.h"
#import "BSOverlayGrabHandleView.h"
#import "BSSpeechTimerMotionHandler.h"
#import "BSOverlayView.h"
#import "RouterSupport.h"


@interface BSSpeechTimerViewControllerIOS ()

@property (nonatomic,strong) UIFont* timerControlFont;

@property (nonatomic,weak) NSTimer* blinkTimer;

@property (nonatomic) BOOL blinkActive;

@property (nonatomic,strong) UIDynamicAnimator* dynamicAnimator;

@property (nonatomic,weak) UIGravityBehavior* overlayViewGravity;
@property (nonatomic,weak) UICollisionBehavior* overlayViewFloor;
@property (nonatomic,weak) UIDynamicItemBehavior* overlayViewBehavior;
@property (nonatomic) BOOL overlayViewMovingUpwards;

@property (nonatomic,strong) UITouch* overlayViewGrabbingTouch;
@property (nonatomic,weak) UIAttachmentBehavior* overlayViewGrabbingAttachment;

@property (nonatomic,weak) UIView* overlayViewGrabHandle;

@property (nonatomic,weak) UILabel* overlayViewSubtitleLabel;


@end

@implementation BSSpeechTimerViewControllerIOS {
    BOOL _overlayViewTriggeredByMotion;
    BOOL _rotateInProgress;
    CGRect _lastStatusBarFrame;
}

-(void) showSelectSpeechTypeAlert
{
    UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"No Speech Type Configured", @"Speech Type button") message:NSLocalizedString(@"Please configure the timer by tapping the Speech Type button.",@"Speech Type button") preferredStyle:UIAlertControllerStyleAlert];
    [alertCtrl addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK", @"Default confirm") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        // nothing
    }]];
    [self presentViewController:alertCtrl animated:YES completion:nil];
}


-(void) button:(UIButton*) button setSpeechTimerControlState:(BSSpeechTimerControlButtonState) state
{
    NSString* title = self.timerControlButtonTitles[@(state)];
    if(title) {
        [button setTitle:title forState:UIControlStateNormal];
    } else {
        [button setTitle:@"" forState:UIControlStateNormal];
    }
}


-(void) checkCompleteOverlayViewGrabWithTouches:(NSSet*) touches
{
    UITouch* overlayViewGrabbingTouch = self.overlayViewGrabbingTouch;
    if (overlayViewGrabbingTouch && [touches containsObject:overlayViewGrabbingTouch]) {
        UIDynamicAnimator* dynamicAnimator = self.dynamicAnimator;
        [dynamicAnimator removeBehavior:self.overlayViewGrabbingAttachment];
        self.overlayViewGrabbingTouch = nil;
    }
}


-(void) showOverlayView
{
    BSOverlayView* overlayView = self.overlayView;
    self.overlayViewBottomConstraint.active = NO;
    UIView* myView = [self view];
    CGRect viewBounds = myView.bounds;
    CGRect overlayFrame = viewBounds;
    overlayFrame.origin.y = -viewBounds.size.height;
    overlayView.frame = overlayFrame;

    [overlayView recacheBackgroundView];
    UIDynamicAnimator* dynamicAnimator = self.dynamicAnimator;
    [dynamicAnimator addBehavior:self.overlayViewGravity];
    [dynamicAnimator addBehavior:self.overlayViewFloor];
    [dynamicAnimator addBehavior:self.overlayViewBehavior];

    CABasicAnimation* moveAnimation = [CABasicAnimation animationWithKeyPath:@"verticalPosition"];
    moveAnimation.duration = [[BSUserInterfaceDefaults defaultInstance][@"overlayGrabHandleAnimationInterval"] doubleValue];
    moveAnimation.fillMode = kCAFillModeForwards;
    moveAnimation.cumulative = YES;
    moveAnimation.repeatCount = FLT_MAX;
    moveAnimation.removedOnCompletion = NO;
    moveAnimation.autoreverses = NO;
    moveAnimation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
    
    moveAnimation.fromValue = @(1);
    moveAnimation.toValue = @(0);
    [self.overlayViewGrabHandle.layer addAnimation:moveAnimation forKey:@"moveAnimation"];
    
    overlayView.hidden = NO;
}


-(void) hideOverlayView
{
    UIDynamicAnimator* dynamicAnimator = self.dynamicAnimator;
    [dynamicAnimator removeBehavior:self.overlayViewBehavior];
    [dynamicAnimator removeBehavior:self.overlayViewGrabbingAttachment];
    [dynamicAnimator removeBehavior:self.overlayViewGravity];
    [dynamicAnimator removeBehavior:self.overlayViewFloor];
    self.overlayViewMovingUpwards = NO;
    _overlayViewTriggeredByMotion = NO;
    if (_overlayView) {
        // don't trigger auto-create when hiding
        self.overlayView.hidden = YES;
        self.overlayViewBottomConstraint.active = YES;
    }
    [self.overlayViewGrabHandle.layer removeAnimationForKey:@"moveAnimation"];
}



-(void) handleStatusBarFrameChanged:(CGRect) statusBarFrame animated:(BOOL) animated
{
    NSLayoutConstraint* topLayoutConstraint = self.topLayoutConstraint;
    UIView* view = self.containerView;
    UIWindow* window = [view window];
    if ([window screen] != [UIScreen mainScreen]) {
        // only the main screen has status bars
        return;
    }
    
    statusBarFrame = [window convertRect:statusBarFrame fromWindow:nil];
    statusBarFrame = [view convertRect:statusBarFrame fromView:nil];
    
    CGFloat statusBarHeight = statusBarFrame.size.height;
    if (statusBarHeight != topLayoutConstraint.constant) {
        void (^updateBlock)(void) = ^{
            topLayoutConstraint.constant = statusBarHeight;
            [view setNeedsLayout];
        };
        
        if (animated) {
            BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
            [UIView animateWithDuration:[params[@"statusBarAnimationInterval"] doubleValue] animations:updateBlock completion:nil];
        } else {
            updateBlock();
        }
    }
}

-(CGFloat) initialTopLayoutConstraintHeight
{
    UIApplication* application = [UIApplication sharedApplication];
    CGRect statusBarFrame = [application statusBarFrame];
    return statusBarFrame.size.height;
}

#pragma mark Factories


//-(UILabel*) newTimerIndicatorLabel
//{
//    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
//    UILabel* label = [UILabel new];
//    label.layer.cornerRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
//    label.textAlignment = NSTextAlignmentCenter;
//    label.numberOfLines = 1;
//    label.adjustsFontSizeToFitWidth = YES;
//    label.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:[params[@"timerIndicatorFontHeight"] floatValue]];
//    return label;
//}

-(CGSize) defaultBoundingSizeForButtonText
{
    const CGRect viewFrame = self.view.frame;
    const CGSize boundingSize = CGSizeMake(MAX(160, viewFrame.size.width), MAX(160, viewFrame.size.height));
    return boundingSize;
}


-(CGSize) calculateMinimumTimerControlSizeForButton:(UIButton*) button
{
    const CGSize boundingSize = [self defaultBoundingSizeForButtonText];
    CGSize controlSize = CGSizeMake(20, 20);
    UIFont* font = self.timerControlFont;
    NSEnumerator *titleEnum = [self.timerControlButtonTitles objectEnumerator];
    NSString* title = nil;
    NSMutableParagraphStyle *paragraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
    [paragraphStyle setLineBreakMode:NSLineBreakByWordWrapping];
    NSDictionary* attributes = @{
        NSFontAttributeName: font,
        NSParagraphStyleAttributeName: paragraphStyle
    };
    while((title = [titleEnum nextObject])) {
        CGRect titleRect = [title boundingRectWithSize:boundingSize options:NSStringDrawingUsesLineFragmentOrigin attributes:attributes context:nil];
        controlSize.width = MAX(controlSize.width, titleRect.size.width);
        controlSize.height = MAX(controlSize.height, titleRect.size.height);
    }
    
    // add insets
    CGFloat leftInset = 1;
    CGFloat rightInset = 1;
    CGFloat topInset = 1;
    CGFloat bottomInset = 1;
    
    if (@available(iOS 15.0, *)) {
        UIButtonConfiguration* buttonConfig = button.configuration;
        if(!buttonConfig) {
            buttonConfig = [UIButtonConfiguration filledButtonConfiguration];
        }
        NSDirectionalEdgeInsets edgeInsets = buttonConfig.contentInsets;
        leftInset = MAX(edgeInsets.leading, leftInset);
        rightInset = MAX(edgeInsets.trailing, rightInset);
        topInset = MAX(edgeInsets.top, topInset);
        bottomInset = MAX(edgeInsets.bottom, bottomInset);
    } else {
        // Fallback on earlier versions
        UIEdgeInsets contentEdgeInsets = button.contentEdgeInsets;
        leftInset = MAX(contentEdgeInsets.left, leftInset);
        rightInset = MAX(contentEdgeInsets.right, rightInset);
        topInset = MAX(contentEdgeInsets.top, topInset);
        bottomInset = MAX(contentEdgeInsets.bottom, bottomInset);
    }
    
    controlSize.width += leftInset + rightInset;
    controlSize.height += topInset + bottomInset;
    
    // round up to even
    controlSize.width = ceilf(controlSize.width / 2) * 2;
    controlSize.height = ceilf(controlSize.height / 2) * 2;
    
    return controlSize;
}


-(CGSize) calculateMinimumButtonSizeForLabel:(NSString*) buttonLabel
{
    const CGSize boundingSize = [self defaultBoundingSizeForButtonText];
    CGSize controlSize = CGSizeMake(4, 4);
    UIFont* font = self.buttonFont;
    NSMutableParagraphStyle *paragraphStyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
    [paragraphStyle setLineBreakMode:NSLineBreakByWordWrapping];
    NSDictionary* attributes = @{
        NSFontAttributeName: font,
        NSParagraphStyleAttributeName: paragraphStyle
    };
    
    CGRect titleRect = [buttonLabel boundingRectWithSize:boundingSize options: NSStringDrawingUsesLineFragmentOrigin attributes:attributes context:nil];
    controlSize.width = MAX(controlSize.width, titleRect.size.width);
    controlSize.height = MAX(controlSize.height, titleRect.size.height);
        
    // add insets
    CGFloat leftInset = 1;
    CGFloat rightInset = 1;
    CGFloat topInset = 1;
    CGFloat bottomInset = 1;
    
    if (@available(iOS 15.0, *)) {
        UIButtonConfiguration* buttonConfig = [UIButtonConfiguration filledButtonConfiguration];
        NSDirectionalEdgeInsets edgeInsets = buttonConfig.contentInsets;
        leftInset = MAX(edgeInsets.leading, leftInset);
        rightInset = MAX(edgeInsets.trailing, rightInset);
        topInset = MAX(edgeInsets.top, topInset);
        bottomInset = MAX(edgeInsets.bottom, bottomInset);
    }
    
    controlSize.width += leftInset + rightInset;
    controlSize.height += topInset + bottomInset;
    
    // round up to even
    controlSize.width = ceilf(controlSize.width / 2) * 2;
    controlSize.height = ceilf(controlSize.height / 2) * 2;
    
    return controlSize;
}

-(BSTimeIntervalView*) newTimerIndicatorLabel
{
    CGRect defaultFrame = CGRectMake(0, 0, 44, 44);
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    BSTimeIntervalView* label = [[BSTimeIntervalView alloc] initWithFrame:defaultFrame];
    //label.wantsLayer = YES;
    label.contentMode = UIViewContentModeRedraw;
    label.separatorDisplayed = YES;
    label.displayFont = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:[params[@"timerIndicatorFontHeight"] floatValue]];
    
    CALayer* layer = label.layer;
    layer.cornerRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
    return label;
}




-(UIButton*) newButton
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    //UIButton* button = [BSContentFitButton buttonWithType:UIButtonTypeSystem];
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.backgroundColor = params[@"defaultButtonBackgroundColor"];
    button.titleLabel.font = [self buttonFont];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    CGFloat innerSpacing = [params[@"controlButtonInset"] doubleValue];
    button.contentEdgeInsets = UIEdgeInsetsMake(innerSpacing, innerSpacing, innerSpacing, innerSpacing);
    if(@available(iOS 13, *)) {
        button.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
        button.titleLabel.textAlignment = NSTextAlignmentCenter;
        button.titleLabel.numberOfLines = 0;
    }
    return button;
}


#pragma mark Notification Handlers

-(void) applicationWillChangeStatusBarFrame:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    if (!_rotateInProgress) {
        NSValue* statusBarFrameValue = userInfo[UIApplicationStatusBarFrameUserInfoKey];
        CGRect statusBarFrame = [statusBarFrameValue CGRectValue];
        [self handleStatusBarFrameChanged:statusBarFrame animated:YES];
    }
}


-(void) uprightStatusChanged:(NSNotification*) notification
{
    BOOL deviceUpright = [notification.userInfo[BSSpeechTimerMotionDeviceIsUprightKey] boolValue];
    UIView* overlayView = _overlayView;
    if (deviceUpright && (!overlayView || _overlayView.hidden)) {
        NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults boolForKey:BSSpeechTimerPrefKeyAlertLiftToFlag]) {
            [self showOverlayView];
            _overlayViewTriggeredByMotion = YES;
        }
    } else if(!deviceUpright && _overlayViewTriggeredByMotion && overlayView) {
        UIDynamicItemBehavior* overlayViewBehavior = self.overlayViewBehavior;
        BSSpeechTimerViewControllerIOS __weak* weakSelf = self;
        overlayViewBehavior.action = ^{
            CGRect currentOverlayViewFrame = overlayView.frame;
            CGFloat visibleHeight = currentOverlayViewFrame.origin.y + currentOverlayViewFrame.size.height;
            if (visibleHeight <= 0) {
                // already invisible
                [weakSelf hideOverlayView];
            }
        };

        weakSelf.overlayViewMovingUpwards = YES;
        weakSelf.overlayViewGravity.gravityDirection = CGVectorMake(0, -1);
    }
}


-(void) windowDidBecomeKey:(NSNotification*) notification
{
    UIWindow* keyWindow = notification.object;
    if (keyWindow != self.view.window) {
        return;
    }
    [self.presenter didBecomeActive];
}

#pragma mark Timer Handlers

-(void) blinkFromTimer:(NSTimer*) timer
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    [UIView animateWithDuration:[params[@"timeIndicatorBlinkInterval"] doubleValue]/2 animations:^{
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
    } completion:^(BOOL finished) {
        self.blinkActive = !self.blinkActive;
    }];
}

#pragma mark UIViewController


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

-(void)loadView
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    const CGRect defaultFrame = CGRectMake(0, 0, 320, 480);
    // creation
    UIView* rootView = [[UIView alloc] initWithFrame:defaultFrame];
    UIView* view = [[UIView alloc] initWithFrame:defaultFrame];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    [rootView addSubview:view];
    
    NSLayoutConstraint* topLayoutConstraint = [NSLayoutConstraint constraintWithItem:view attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:rootView attribute:NSLayoutAttributeTop multiplier:1 constant:[self initialTopLayoutConstraintHeight]];
    self.topLayoutConstraint = topLayoutConstraint;

    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view);
    [rootView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[view]|" options:0 metrics:nil views:viewBindings]];
    [rootView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[view]|" options:0 metrics:nil views:viewBindings]];
    [rootView addConstraint:topLayoutConstraint];
    
    view.backgroundColor = params[@"defaultBackgroundColor"];

    [view addSubview:self.timeIntervalView];

    self.containerView = view;
    self.view = rootView;
}


- (void)viewDidLoad
{
    [super viewDidLoad];
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(uprightStatusChanged:) name:BSSpeechTimerMotionDeviceUprightStatusChanged object:nil];
    [nc addObserver:self selector:@selector(applicationWillChangeStatusBarFrame:) name:
     UIApplicationWillChangeStatusBarFrameNotification object:nil];
    [nc addObserver:self selector:@selector(windowDidBecomeKey:) name:UIWindowDidBecomeKeyNotification object:nil];
    // During restoration, the managed object context is usually nil at this point, so we can't use the data objects
    //DDLogDebug(@"ManagedObjectContext: %@",self.speechTimerLogic.managedObjectContext);
    
    _lastStatusBarFrame = [[UIApplication sharedApplication] statusBarFrame];
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self.presenter refreshPresentation];
}


- (void)didReceiveMemoryWarning
{    
    if (_overlayView && _overlayView.hidden) {
        [_overlayView removeFromSuperview];
        _overlayView = nil;
        self.overlayViewGrabbingTouch = nil;
        self.overlayViewBottomConstraint = nil;
    }
    
}


-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    
//    if (_timerIndicatorGreenLabel) {
//        [coder encodeObject:_timerIndicatorGreenLabel.text forKey:@"timerIndicatorGreenLabelText"];
//    }
//    if (_timerIndicatorYellowLabel) {
//        [coder encodeObject:_timerIndicatorYellowLabel.text forKey:@"timerIndicatorYellowLabelText"];
//    }
//    if (_timerIndicatorRedLabel) {
//        [coder encodeObject:_timerIndicatorRedLabel.text forKey:@"timerIndicatorRedLabelText"];
//    }
    if (_timeIntervalView) {
        [coder encodeDouble:_timeIntervalView.displayedTime forKey:@"timeIntervalViewDisplayedTime"];
        [coder encodeBool:_timeIntervalView.separatorDisplayed forKey:@"timeIntervalViewSeparatorDisplayed"];
    }
    if (_startButton) {
        [coder encodeButtonTitle:_startButton forKey:@"startButtonTitle"];
    }
    if (_stopButton) {
        [coder encodeButtonTitle:_stopButton  forKey:@"stopButtonTitle"];
    }
    if (_timerProgressView) {
        [coder encodeFloat:_timerProgressView.progress forKey:@"timerProgressViewProgress"];
    }
//    if (_timerProgressStopLabel) {
//        [coder encodeObject:_timerProgressStopLabel.text forKey:@"timerProgressStopLabelText"];
//    }
    
    [coder encodeButtonTitle:_speechTypeSelectionButton forKey:@"speechTypeSelectionButtonTitle"];
    
    if (self.blinkTimer) {
        [coder encodeBool:YES forKey:@"blinkTimerActive"];
    }
    [coder encodeObject:self.timerIndicatorGreenLabel.backgroundColor forKey:@"timerIndicatorGreenBackgroundColor"];
    [coder encodeObject:self.timerIndicatorYellowLabel.backgroundColor forKey:@"timerIndicatorYellowBackgroundColor"];
    [coder encodeObject:self.timerIndicatorRedLabel.backgroundColor forKey:@"timerIndicatorRedBackgroundColor"];
}


-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
//    if (_timerIndicatorGreenLabel) {
//        _timerIndicatorGreenLabel.text = [coder decodeObjectForKey:@"timerIndicatorGreenLabelText"];
//    }
//    if (_timerIndicatorYellowLabel) {
//        _timerIndicatorYellowLabel.text = [coder decodeObjectForKey:@"timerIndicatorYellowLabelText"];
//    }
//    if (_timerIndicatorRedLabel) {
//        _timerIndicatorRedLabel.text = [coder decodeObjectForKey:@"timerIndicatorRedLabelText"];
//    }
    if (_timeIntervalView) {
        _timeIntervalView.displayedTime = [coder decodeDoubleForKey:@"timeIntervalViewDisplayedTime"];
        _timeIntervalView.separatorDisplayed = [coder decodeBoolForKey:@"timeIntervalViewSeparatorDisplayed"];
    }
    if (_startButton) {
        [coder decodeButtonTitle:_startButton forKey:@"startButtonTitle"];
    }
    if (_stopButton) {
        [coder decodeButtonTitle:_stopButton forKey:@"stopButtonTitle"];
    }
    if (_timerProgressView) {
        _timerProgressView.progress = [coder decodeFloatForKey:@"timerProgressViewProgress"];
    }
//    if (_timerProgressStopLabel) {
//        _timerProgressStopLabel.text = [coder decodeObjectForKey:@"timerProgressStopLabelText"];
//    }
    [coder decodeButtonTitle:_speechTypeSelectionButton forKey:@"speechTypeSelectionButtonTitle"];
    
    if ([coder decodeBoolForKey:@"blinkTimerActive"]) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        self.blinkTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"timeIndicatorBlinkInterval"] doubleValue] target:self selector:@selector(blinkFromTimer:) userInfo:nil repeats:YES];
    }
    self.timerIndicatorGreenLabel.backgroundColor = [coder decodeObjectForKey:@"timerIndicatorGreenBackgroundColor"];
    self.timerIndicatorYellowLabel.backgroundColor = [coder decodeObjectForKey:@"timerIndicatorYellowBackgroundColor"];
    self.timerIndicatorRedLabel.backgroundColor = [coder decodeObjectForKey:@"timerIndicatorRedBackgroundColor"];
}

-(void)applicationFinishedRestoringState
{
    [super applicationFinishedRestoringState];
    //DDLogDebug(@"Managed Object Context: %@",self.speechTimerLogic.managedObjectContext);
}

- (void)viewWillTransitionToSize:(CGSize)size
       withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    _rotateInProgress = YES;
    BOOL currentIsPortrait = ![self isLandscape];
    BOOL nextIsPortrait = size.height > size.width;
    if (currentIsPortrait != nextIsPortrait) {
        // rotating to different orientation, remove overlay
        [self hideOverlayView];
    }
    [coordinator animateAlongsideTransition:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        // nothing yet
    } completion:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        self->_rotateInProgress = NO;
        [self.timeIntervalView setNeedsDisplay];
        if (self->_overlayView) {
            [self->_overlayView recacheBackgroundView];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if ([self prefersStatusBarHidden]) {
                [self handleStatusBarFrameChanged:CGRectZero animated:YES];
            } else {
                UIApplication* app = [UIApplication sharedApplication];
                CGRect statusBarFrame = [app statusBarFrame];
                [self handleStatusBarFrameChanged:statusBarFrame animated:YES];
            }
        });
    }];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event
{
    UIView* overlayView = _overlayView;
    if (overlayView && !overlayView.hidden) {
        UIView* view = self.view;

        UITouch* touch = [touches anyObject];
        CGPoint touchLocation = [touch locationInView:view];
        CGRect overlayViewFrame = overlayView.frame;
        if (CGRectContainsPoint(overlayViewFrame, touchLocation) && !self.overlayViewGrabbingAttachment) {
            UIDynamicAnimator* dynamicAnimator = self.dynamicAnimator;
            CGRect viewBounds = view.bounds;
            CGPoint anchorLocation = CGPointMake(viewBounds.size.width/2, touchLocation.y);
            UIAttachmentBehavior* overlayViewGrabbingAttachment = [[UIAttachmentBehavior alloc] initWithItem:overlayView attachedToAnchor:anchorLocation];
            // apparently without these "damping" and "frequency" parameters, attachment behaviors can cause the object to go through a collision boundary by one point, and made the object to got "stuck" within the boundary line.
            overlayViewGrabbingAttachment.damping = 0.8f;
            overlayViewGrabbingAttachment.frequency = 2;
            [dynamicAnimator addBehavior:overlayViewGrabbingAttachment];
            self.overlayViewGrabbingAttachment = overlayViewGrabbingAttachment;
            self.overlayViewGrabbingTouch = touch;
            
            BSSpeechTimerViewControllerIOS __weak* weakSelf = self;
            UIDynamicItemBehavior* overlayViewBehavior = self.overlayViewBehavior;
            float overlayCompletionHideTresholdRatio = [[BSUserInterfaceDefaults defaultInstance][@"overlayCompletionHideTresholdRatio"] floatValue];
            overlayViewBehavior.action = ^{
                CGRect currentOverlayViewFrame = overlayView.frame;
                CGRect currentViewBounds = view.bounds;
                CGFloat visibleHeight = currentOverlayViewFrame.origin.y + currentOverlayViewFrame.size.height;
                if (visibleHeight <= 0) {
                    // already invisible
                    [weakSelf hideOverlayView];
                } else if (visibleHeight / currentViewBounds.size.height <= overlayCompletionHideTresholdRatio) {
                    // almost invisible – reverse the gravity to get rid of it.
                    if (!weakSelf.overlayViewMovingUpwards) {
                        weakSelf.overlayViewMovingUpwards = YES;
                        weakSelf.overlayViewGravity.gravityDirection = CGVectorMake(0, -1);
                    }
                }
            };

            return;
        }
    }
    [super touchesBegan:touches withEvent:event];
}


-(void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event
{
    UITouch* overlayViewGrabbingTouch = self.overlayViewGrabbingTouch;
    if (overlayViewGrabbingTouch && [touches containsObject:overlayViewGrabbingTouch]) {
        UIView* view = self.view;
        CGRect viewBounds = view.bounds;
        CGPoint touchLocation = [overlayViewGrabbingTouch locationInView:view];
        CGPoint anchorPoint = CGPointMake(viewBounds.size.width/2, touchLocation.y);
        UIAttachmentBehavior* overlayViewGrabbingAttachment = self.overlayViewGrabbingAttachment;
        overlayViewGrabbingAttachment.anchorPoint = anchorPoint;
    }
    [super touchesMoved:touches withEvent:event];
}


- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event
{
    [self checkCompleteOverlayViewGrabWithTouches:touches];
    [super touchesEnded:touches withEvent:event];
}


- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event
{
    [self checkCompleteOverlayViewGrabWithTouches:touches];
    [super touchesCancelled:touches withEvent:event];
}

#pragma mark NSObject

+(instancetype) new
{
    BSSpeechTimerViewControllerIOS* ctrl = [[self alloc] init];
    return ctrl;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.blinkTimer invalidate];
}

#pragma mark Property Access

-(UIFont*) buttonFont
{
    if (@available(iOS 9, *)) {
        return [UIFont preferredFontForTextStyle:UIFontTextStyleTitle1];
    } else {
        return [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    }
}

-(UIFont*) timerControlFont
{
    if (!_timerControlFont) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        const CGFloat fontHeight = [params[@"timerControlFontHeight"] floatValue];
        UIFont* buttonFont = self.buttonFont;
        _timerControlFont = [buttonFont fontWithSize:MAX(fontHeight, buttonFont.pointSize)];
    }
    return _timerControlFont;
}

-(UIProgressView *)timerProgressView
{
    if (!_timerProgressView) {
        _timerProgressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    }
    return _timerProgressView;
}


-(BSTimeIntervalView *)timeIntervalView
{
    if (!_timeIntervalView) {
        _timeIntervalView = [[BSTimeIntervalView alloc] initWithFrame:CGRectMake(0, 0, 320, 160)];
        _timeIntervalView.displayFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _timeIntervalView.backgroundColor = params[@"defaultBackgroundColor"];
        _timeIntervalView.textColor = params[@"defaultTextColor"];
        _timeIntervalView.contentMode = UIViewContentModeRedraw;
    }
    return _timeIntervalView;
}


-(UIButton *)startButton
{
    if (!_startButton) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _startButton = [self newButton];
        _startButton.backgroundColor = params[@"startButtonBackgroundColor"];
        [_startButton setTitleColor:params[@"startButtonTextColor"] forState:UIControlStateNormal];
        [_startButton addTarget:self action:@selector(greenButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        _startButton.titleLabel.font = self.timerControlFont;
    }
    return _startButton;
}


-(UIButton *)stopButton
{
    if (!_stopButton) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _stopButton = [self newButton];
        _stopButton.backgroundColor = params[@"stopButtonBackgroundColor"];
        [_stopButton setTitleColor:params[@"stopButtonTextColor"] forState:UIControlStateNormal];
        [_stopButton addTarget:self action:@selector(redButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        _stopButton.titleLabel.font = self.timerControlFont;
    }
    return _stopButton;
}

@synthesize timerProgressStopLabel = _timerProgressStopLabel;

//-(UILabel *)timerProgressStopLabel
//{
//    if (!_timerProgressStopLabel) {
//        _timerProgressStopLabel = [UILabel new];
//        _timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
//        _timerProgressStopLabel.numberOfLines = 1;
//        _timerProgressStopLabel.text = @" ";
//        _timerProgressStopLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
//        [_timerProgressStopLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
//    }
//    return _timerProgressStopLabel;
//}

-(BSTimeIntervalView *)timerProgressStopLabel
{
    if (!_timerProgressStopLabel) {
        _timerProgressStopLabel = [[BSTimeIntervalView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)];
//        _timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
//        _timerProgressStopLabel.numberOfLines = 1;
//        _timerProgressStopLabel.text = @" ";
        _timerProgressStopLabel.displayFont = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
        [_timerProgressStopLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    }
    return _timerProgressStopLabel;
}


@synthesize timerIndicatorGreenLabel = _timerIndicatorGreenLabel;

-(BSTimeIntervalView*) timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];
        _timerIndicatorGreenLabel.layer.backgroundColor = [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
        _timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    }
    return _timerIndicatorGreenLabel;
}


@synthesize timerIndicatorYellowLabel = _timerIndicatorYellowLabel;

-(BSTimeIntervalView *)timerIndicatorYellowLabel
{
    if (!_timerIndicatorYellowLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerIndicatorYellowLabel = [self newTimerIndicatorLabel];
        _timerIndicatorYellowLabel.layer.backgroundColor = [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
        _timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    }
    return _timerIndicatorYellowLabel;
}


@synthesize timerIndicatorRedLabel = _timerIndicatorRedLabel;

-(BSTimeIntervalView *)timerIndicatorRedLabel
{
    if (!_timerIndicatorRedLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerIndicatorRedLabel = [self newTimerIndicatorLabel];
        _timerIndicatorRedLabel.layer.backgroundColor = [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
        _timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
    }
    return _timerIndicatorRedLabel;
}

-(NSString *)speechTypeSelectionButtonTitle
{
    return NSLocalizedString(@"Speech Type",@"Speech type button label");
}

-(UIButton *)speechTypeSelectionButton
{
    if (!_speechTypeSelectionButton) {

        _speechTypeSelectionButton = [self newButton];
        // TODO: add orator name and load from the memento.
        [_speechTypeSelectionButton setTitle:self.speechTypeSelectionButtonTitle forState:UIControlStateNormal];
        [_speechTypeSelectionButton addTarget:self action:@selector(selectSpeechType:) forControlEvents:UIControlEventTouchUpInside];
        _speechTypeSelectionButton.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
        _speechTypeSelectionButton.titleLabel.numberOfLines = 0;
        _speechTypeSelectionButton.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    }
    return _speechTypeSelectionButton;
}


-(NSString *)flagTriggerButtonTitle
{
    return NSLocalizedString(@"Flag", @"Timer Button");
}

-(UIButton *)flagTriggerButton
{
    if (!_flagTriggerButton) {
        _flagTriggerButton = [self newButton];
        [_flagTriggerButton setTitle:self.flagTriggerButtonTitle forState:UIControlStateNormal];
        [_flagTriggerButton addTarget:self action:@selector(toggleFlag:) forControlEvents:UIControlEventTouchUpInside];
        _flagTriggerButton.titleLabel.adjustsFontSizeToFitWidth = YES;
        _flagTriggerButton.titleLabel.minimumScaleFactor = 0.4;
    }
    return _flagTriggerButton;
}

@synthesize overlayView = _overlayView;

-(BSOverlayView*) overlayView
{
    if (!_overlayView) {
        CGRect defaultFrame = CGRectMake(0, 0, 320, 320);
        UIView* containerView = self.containerView;
        UIView* myView = [self view];

        BSOverlayView* overlayView = [[BSOverlayView alloc] initWithFrame:defaultFrame];
        overlayView.backgroundView = containerView;
        [myView insertSubview:overlayView aboveSubview:containerView];
        
        _overlayView = overlayView;
        BSUserInterfaceDefaults* defaults = [BSUserInterfaceDefaults defaultInstance];
        overlayView.translatesAutoresizingMaskIntoConstraints = NO;
        
        float timerFlagTextAlphaValue = [defaults[@"timerFlagTextAlphaValue"] floatValue];
        overlayView.backgroundColor = defaults[@"defaultBackgroundColor"];
        overlayView.hidden = YES;
        NSDictionary* layoutMetris = [defaults layoutMetrics];
        BSOverlayGrabHandleView* grabHandleImageView = [[BSOverlayGrabHandleView alloc] initWithFrame:defaultFrame];
        grabHandleImageView.opaque = NO;
        grabHandleImageView.translatesAutoresizingMaskIntoConstraints = NO;
        grabHandleImageView.layer.contentsScale = [UIScreen mainScreen].scale;

        UIColor* overlayTextColor = [defaults[@"defaultTextColor"] colorWithAlphaComponent:timerFlagTextAlphaValue];
        
        UILabel* handleTitle = [[UILabel alloc] initWithFrame:defaultFrame];
        handleTitle.text = NSLocalizedString(@"Lift to Dismiss",@"Overlay View Title");
        handleTitle.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle1];
        handleTitle.textColor = overlayTextColor;
        handleTitle.translatesAutoresizingMaskIntoConstraints = NO;
        
        UILabel* handleSubtitle = [[UILabel alloc] initWithFrame:defaultFrame];
        handleSubtitle.text = NSLocalizedString(@"This overlay will change color as according to the current time mark.", @"Overlay View Subtitle");
        handleSubtitle.textColor = overlayTextColor;
        handleSubtitle.translatesAutoresizingMaskIntoConstraints = NO;
        handleSubtitle.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCallout];
        //handleSubtitle.lineBreakMode = NSLineBreakByWordWrapping;
        handleSubtitle.adjustsFontSizeToFitWidth = YES;
        handleSubtitle.minimumScaleFactor = 0.5f;
        handleSubtitle.numberOfLines = 0;
        
        if(@available(iOS 13,*)) {
            handleSubtitle.minimumScaleFactor = 0.7f;
            handleTitle.lineBreakMode = NSLineBreakByWordWrapping;
            handleTitle.numberOfLines = 0;
            handleSubtitle.lineBreakMode = NSLineBreakByWordWrapping;
        }

        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(overlayView,grabHandleImageView,handleTitle,handleSubtitle);

        
        [_overlayView addSubview:grabHandleImageView];
        [_overlayView addSubview:handleTitle];
        [_overlayView addSubview:handleSubtitle];
        
        // Horizontal constraints
        
        [_overlayView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-[grabHandleImageView(overlayGrabHandleWidthMetric)]-[handleTitle]-(>=0)-|" options:0 metrics:layoutMetris views:viewBindings]];
        [_overlayView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-[grabHandleImageView(overlayGrabHandleWidthMetric)]-[handleSubtitle]-|" options:0 metrics:layoutMetris views:viewBindings]];

        // Vertical Constraints
        [_overlayView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-(>=0)-[grabHandleImageView(overlayGrabHandleHeightMetric)]|" options:0 metrics:layoutMetris views:viewBindings]];
        [_overlayView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[handleTitle]-0-[handleSubtitle]" options:0 metrics:layoutMetris views:viewBindings]];

        [_overlayView addConstraint:[NSLayoutConstraint constraintWithItem:handleSubtitle attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:handleTitle attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
        [_overlayView addConstraint:[NSLayoutConstraint constraintWithItem:handleSubtitle attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:grabHandleImageView attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
        
        
         
        // [myView addSubview:_overlayView];
        [myView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[overlayView]|" options:0 metrics:nil views:viewBindings]];
        [myView addConstraint:[NSLayoutConstraint constraintWithItem:_overlayView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:myView attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        // lock bottom
        NSLayoutConstraint* overlayViewBottomConstraint = [NSLayoutConstraint constraintWithItem:overlayView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:myView attribute:NSLayoutAttributeTop multiplier:1 constant:0];
        self.overlayViewBottomConstraint = overlayViewBottomConstraint;
        [myView addConstraint:overlayViewBottomConstraint];
        
        [overlayView setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
        [overlayView setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisVertical];
        
        self.overlayViewGrabHandle = grabHandleImageView;
        self.overlayViewSubtitleLabel = handleSubtitle;
    }
    return _overlayView;
}


@synthesize dynamicAnimator = _dynamicAnimator;

-(UIDynamicAnimator *)dynamicAnimator
{
    if (!_dynamicAnimator) {
        _dynamicAnimator = [[UIDynamicAnimator alloc] initWithReferenceView:self.view];
    }
    return _dynamicAnimator;
}

-(UIGravityBehavior *)overlayViewGravity
{
    UIGravityBehavior* overlayViewGravity = _overlayViewGravity;
    if (!overlayViewGravity) {
        _overlayViewGravity = overlayViewGravity = [[UIGravityBehavior alloc] initWithItems:@[self.overlayView]];
    }
    return overlayViewGravity;
}

-(UICollisionBehavior *)overlayViewFloor
{
    UICollisionBehavior* overlayViewFloor = _overlayViewFloor;
    if (!overlayViewFloor) {
        _overlayViewFloor = overlayViewFloor = [[UICollisionBehavior alloc] initWithItems:@[self.overlayView]];
        UIView* myView = [self view];
        CGRect viewBounds = myView.bounds;
        overlayViewFloor.collisionMode = UICollisionBehaviorModeBoundaries;
        
        CGRect floorRect = CGRectMake(0, viewBounds.size.height + 0.5f, viewBounds.size.width, 1);
        [overlayViewFloor addBoundaryWithIdentifier:@"floor" forPath:[UIBezierPath bezierPathWithRect:floorRect]];
    }
    return overlayViewFloor;
}

-(UIDynamicItemBehavior *)overlayViewBehavior
{
    UIDynamicItemBehavior* overlayViewBehavior = _overlayViewBehavior;
    if (!overlayViewBehavior) {
        UIView* overlayView = self.overlayView;
        NSArray* items = @[overlayView];
        _overlayViewBehavior = overlayViewBehavior = [[UIDynamicItemBehavior alloc] initWithItems: items];
        overlayViewBehavior.allowsRotation = NO;
    }
    return overlayViewBehavior;
}

@synthesize presenter = _presenter;

-(void)setPresenter:(BSSpeechTimerPresenter *)presenter
{
    if (_presenter != presenter) {
        _presenter = presenter;
        presenter.output = self;
    }
}

@synthesize timerControlButtonTitles = _timerControlButtonTitles;

-(NSDictionary*) timerControlButtonTitles
{
    if(!_timerControlButtonTitles) {
        _timerControlButtonTitles = @{
            @(BSSpeechTimerControlButtonStateStart) : NSLocalizedString(@"Start",@"Button Label"),
            @(BSSpeechTimerControlButtonStateStop)  : NSLocalizedString(@"Stop",@"Button Label"),
            @(BSSpeechTimerControlButtonStatePause) : NSLocalizedString(@"Pause",@"Button Label"),
            @(BSSpeechTimerControlButtonStateResume): NSLocalizedString(@"Resume",@"Button Label"),
            @(BSSpeechTimerControlButtonStateReset) : NSLocalizedString(@"Reset",@"Button Label")
        };
    }
    return _timerControlButtonTitles;
}

#pragma mark Action Handlers

-(void) selectSpeechType:(id) sender
{
    [self.presenter showSpeechTypeSelectionFrom:self];
}


-(void) greenButtonPressed:(id) sender
{
    [self.presenter greeenButtonPressedFrom:self];
}


-(void) redButtonPressed:(id) sender
{
    [self.presenter redButtonPressedFrom:self];
}


-(void) toggleFlag:(id) sender
{
    
    UIView* overlayView = self.overlayView;
    if (overlayView.hidden) {
        [self showOverlayView];
    } else {
        [self hideOverlayView];
    }
}


#pragma mark UIViewControllerRestoration

#pragma mark BSAdvertisingManagerDelegate

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) bannerView animated:(BOOL) animated
{
    return NO;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr removeBannerAdView:(UIView*) bannerView animated:(BOOL) animated
{
    return NO;
}


// MARK: - BSSpeechTimerPresenterOutput

-(void) updateGreenButton:(BSSpeechTimerControlButtonState) greenButtonState redButton:(BSSpeechTimerControlButtonState) redButtonState
{
    [self button:self.startButton setSpeechTimerControlState:greenButtonState];
    [self button:self.stopButton setSpeechTimerControlState:redButtonState];
}


-(void) updateSpeechTypeName:(NSString*) speechTypeName oratorName:(NSString*) oratorName;
{
    // prevent auto-create
    if (!_speechTypeSelectionButton) {
        return;
    }
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    // construct speech type
    NSDictionary* speechTypeAttributes = @{
                                           NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline],
                                           NSForegroundColorAttributeName : params[@"tintColor"],
                                           };
    NSMutableAttributedString* speechTypeString = [[NSMutableAttributedString alloc] initWithString:BSNotNilString(speechTypeName) attributes:speechTypeAttributes];
    
    if (oratorName.length > 0) {
        [speechTypeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n"]];
        NSDictionary* oratorNameAttributes = @{
                                               NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline],
                                               NSForegroundColorAttributeName : params[@"defaultTextColor"],
                                               };
        NSAttributedString* oratorNameString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@",oratorName] attributes:oratorNameAttributes];
        [speechTypeString appendAttributedString:oratorNameString];
        
    }
    _speechTypeSelectionButton.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
    _speechTypeSelectionButton.titleLabel.numberOfLines = 0;

    [_speechTypeSelectionButton setAttributedTitle:speechTypeString forState:UIControlStateNormal];
    //[_speechTypeSelectionButton setNeedsLayout];
    //[self.containerView setNeedsLayout];
}


-(void) updateTimeDisplay:(NSTimeInterval) displayedTime showTimeSeparator:(BOOL) showSeparator currentProgress:(float) progress;
{
    BSTimeIntervalView* timeIntervalView = _timeIntervalView;
    timeIntervalView.displayedTime = displayedTime;
    timeIntervalView.separatorDisplayed = showSeparator;
    
    BOOL isViewLoaded = self.viewIfLoaded.window != nil;
    // if progress == 0 meaning that the view could be resuming – don't animate the change.
    BOOL animated = _timerProgressView.progress != 0 && isViewLoaded;
    [_timerProgressView setProgress:progress animated:animated];
}


-(void) updateTimeIndicatorGreenValue:(NSTimeInterval) timeMarkGreenValue yellowValue:(NSTimeInterval) timeMarkYellowValue redValue:(NSTimeInterval)  timeMarkRedValue blinkValue:(NSTimeInterval) timeMarkBlinkValue;
{
    self.timerIndicatorGreenLabel.displayedTime = timeMarkGreenValue;
    self.timerIndicatorYellowLabel.displayedTime = timeMarkYellowValue;
    self.timerIndicatorRedLabel.displayedTime = timeMarkRedValue;
    self.timerProgressStopLabel.displayedTime = timeMarkBlinkValue;
}


-(void) updateTimeMarkFrom:(BSSpeechTimeMark) lastTimeMark into:(BSSpeechTimeMark) currentTimeMark;
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    BSOverlayView* overlayView = self.overlayView;

    NSTimeInterval animationDuration = [params[@"timeIndicatorColorChangeAnimationInterval"] doubleValue];
    [UIView animateWithDuration:animationDuration animations:^{
        // update the background color of the layers and not the labels to make animations work.
        // http://stackoverflow.com/questions/3762561/how-to-animate-the-background-color-of-a-uilabel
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
                [self.blinkTimer  invalidate];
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
            }
                break;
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
    } completion:^(BOOL finished){
        if (finished) {
            [overlayView recacheBackgroundView];
        }
    }];
    
    void (^updateOverlayViewBlock)(void) = ^{
        switch (currentTimeMark) {
            case BSSpeechTimeMarkGreen:
                //overlayView.layer.backgroundColor =  [[params[@"timerIndicatorGreenBackgroundColor"] colorWithAlphaComponent:timerFlagAlphaValue] CGColor];
                overlayView.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
                self.overlayViewSubtitleLabel.text = NSLocalizedString(@"Show this to the orator to indicate that the minimum time has elapsed.", @"Time Mark Subheading");
                break;
            case BSSpeechTimeMarkYellow:
                //overlayView.layer.backgroundColor =  [[params[@"timerIndicatorYellowBackgroundColor"] colorWithAlphaComponent:timerFlagAlphaValue] CGColor];
                overlayView.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
                self.overlayViewSubtitleLabel.text = NSLocalizedString(@"Alert the orator to quickly finish the speech.", @"Time Mark Subheading");
                break;
                
            case BSSpeechTimeMarkRed:
            case BSSpeechTimeMarkBlink:
                //overlayView.layer.backgroundColor =  [[params[@"timerIndicatorRedBackgroundColor"] colorWithAlphaComponent:timerFlagAlphaValue] CGColor];
                overlayView.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
                self.overlayViewSubtitleLabel.text = NSLocalizedString(@"Inform the orator to step down immediately.", @"Time Mark Subheading");
                break;
            case BSSpeechTimeMarkNone:
            case BSSpeechTimeMarkStarted:
                // overlayView.layer.backgroundColor = [[params[@"defaultBackgroundColor"] colorWithAlphaComponent:timerFlagAlphaValue] CGColor];
                overlayView.backgroundColor = params[@"defaultBackgroundColor"];
                self.overlayViewSubtitleLabel.text = NSLocalizedString(@"This overlay will change color as according to the current time mark.", @"Overlay View Subtitle");
                break;
            default:
                break;
        }
    };
    void(^updateOverlayViewCompletionBlock)(BOOL) = ^(BOOL finished) {
        [overlayView recacheBackgroundView];
    };
    
    if (overlayView.hidden) {
        // when hidden, just update without animation
        updateOverlayViewBlock();
        updateOverlayViewCompletionBlock(YES);
    } else {
        // because the blurred background isn't updated real-time, we need to have a shorter animation duration for the overlay so that the delayed update is not noticeable.
        NSTimeInterval overlayTransitionDuration = animationDuration / 2;
        [UIView transitionWithView:overlayView duration:overlayTransitionDuration options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
            // Tips on fade animation
            // http://stackoverflow.com/questions/8567420/redrawing-a-uiview-with-a-fade-animation

            updateOverlayViewBlock();
            [overlayView.layer displayIfNeeded];
        } completion:^(BOOL finished){
            if (finished) {
                [UIView transitionWithView:overlayView duration:overlayTransitionDuration options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
                    [overlayView recacheBackgroundView];
                    [overlayView.layer displayIfNeeded];
                } completion:updateOverlayViewCompletionBlock];
            } else {
                updateOverlayViewCompletionBlock(finished);
            }
        }];
    }
}


@end
